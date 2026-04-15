import express from "express";
const router = express.Router()
import db from "../seeder/db.js";
import { requireRole } from "./middleware.js";
import { classifyStudent } from "./classifyStudents.js";
import { checkProgrammeAuth } from "./middleware.js";

/**
 * Dashboard for classification users, needs data for graphs
 */
router.get('/dashboard', requireRole('classification'), async (req, res) => {
    const userId = req.session.user.id;

    // Get programmes assigned to user with sum of statuses
    let sql = `
        SELECT 
            p.id,
            p.name,
            SUM(CASE WHEN s.classification_status = 'approved' THEN 1 ELSE 0 END) AS approved,
            SUM(CASE WHEN s.classification_status = 'overridden' THEN 1 ELSE 0 END) AS overridden,
            SUM(CASE WHEN s.classification_status = 'calculated' THEN 1 ELSE 0 END) AS calculated,
            SUM(CASE WHEN s.classification_status IS NULL THEN 1 ELSE 0 END) AS not_calculated
        FROM programmes p
        JOIN assignments a ON p.id = a.programme_id
        JOIN students s ON s.programme_id = p.id
        WHERE a.user_id = ?
        GROUP BY p.id, p.name`;
    const [programmes] = await db.query(sql, [userId]);

    // Get final classification split across all assigned students
    sql = `SELECT 
        p.id,
        p.name,
        COALESCE(c.proposed_classification, 'Not Calculated') AS classification,
        COUNT(*) AS count
    FROM students s
    JOIN assignments a ON s.programme_id = a.programme_id
    JOIN programmes p ON p.id = s.programme_id
    LEFT JOIN classifications c ON c.student_id = s.id
    WHERE a.user_id = ?
    GROUP BY p.id, p.name, c.proposed_classification`;
    const [classifications] = await db.query(sql, [userId]);

    res.render('classificationDashboard', {
        user: req.session.user,
        programmes,
        classifications
    });

});

/**
 * Page where user sees programmes they are assigned to
 */
router.get('/programmes', requireRole('classification'), async (req, res) => {
    try {
        const userId = req.session.user.id;

        const sql = `
            SELECT p.*
            FROM programmes p
            JOIN assignments a ON p.id = a.programme_id
            WHERE a.user_id = ?`;

        const [programmes] = await db.query(sql, [userId]);

        res.render('programmes', { programmes });

    } catch (err) {
        console.log(err);
        res.status(500).send("Error loading programmes");
    }
});

/**
 * Page where user can see students etc in a specific programme
 * Must check user is assigned to programme
 * Gets student information from programme id
 */
router.get('/programme/:id', requireRole('classification'), async (req, res) => {
    const programmeId = req.params.id;
    const userId = req.session.user.id;

    try {
        //Check programme is assigned to user - security
        if (!await checkProgrammeAuth(userId, programmeId, db)) {
            return res.status(403).send("Not authorised");
        }

        let sql = `SELECT * FROM programmes WHERE id = ?`;
        const [[programme]] = await db.query(sql, [programmeId]);
        //COALESCE chooses the first non-Null value
        sql = `SELECT s.*, 
            COALESCE(s.final_classification, cr.proposed_classification) AS proposed_classification
        FROM students s
        LEFT JOIN classifications cr ON s.id = cr.student_id
        WHERE s.programme_id = ?`;
        const [students] = await db.query(sql, [programmeId]);

        res.render('programmeViews', {
            programme,
            students
        });

    } catch (err) {
        console.log(err);
        res.status(500).send("Error loading programme");
    }
});

/**
 * Page where user can view and edit rules for specific programme
 * Must check user is assigned to programme
 * Gets programme rules, returns default if none are defined
 */
router.get('/manageRules/:id', requireRole('classification'), async (req, res) => {
    try {
        const programmeId = req.params.id;
        const userId = req.session.user.id;

        checkProgrammeAuth(userId, programmeId, db);

        const [programmes] = await db.query(`SELECT * FROM programmes WHERE id = ?`, [programmeId]);
        const programme = programmes[0];


        // Get programme specific rules, fall back to default if none
        let sql = `SELECT * FROM programme_rules WHERE programme_id = ?`;
        let [p_rules] = await db.query(sql, [programmeId]);
        let isDefault = false;

        if (p_rules.length === 0) {
            sql = `SELECT * FROM programme_rules WHERE programme_id IS NULL`;
            [p_rules] = await db.query(sql);
            isDefault = true;
        }
        let rules = p_rules[0];

        res.render('manageRules', { programme, rules, isDefault });
    } catch (err) {
        console.log(err);
        res.status(500).send("Error loading programmes");
    }
});

/**
 * Post for saving updated programme rules
 * Performs some validation checks
 */
router.post('/updateProgrammeRules/:id', requireRole('classification'), async (req, res) => {
    const {
        programme_id,
        y2_weight,
        y3_weight,
        first_boundary,
        upper_second_boundary,
        lower_second_boundary,
        third_boundary,
        max_failed_modules,
        compensation_allowed,
        compensation_min_mark,
        dissertation_min_mark,
        resit_capped,
        resit_capped_at,
        pass_mark,
    } = req.body;
    const userId = req.session.user.id;
    if (!await checkProgrammeAuth(userId, programme_id, db)) {
        return res.status(403).send("Not authorised");
    }

    if (Number(y2_weight) + Number(y3_weight) !== 100) {
        return res.status(400).send("ERROR: Weights must total 100"); //Is this redundant?
    }

    if (!(first_boundary > upper_second_boundary && upper_second_boundary > lower_second_boundary && lower_second_boundary > third_boundary)) {
        return res.status(400).send("ERROR: Boundarys must be in descending order");
    }

    try {
        const sql = `
            INSERT INTO programme_rules (
                programme_id,
                y2_weight,
                y3_weight,
                first_boundary,
                upper_second_boundary,
                lower_second_boundary,
                third_boundary,
                max_failed_modules,
                compensation_allowed,
                compensation_min_mark,
                dissertation_min_mark,
                resit_capped,
                resit_capped_at,
                pass_mark
                
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ? )
            ON DUPLICATE KEY UPDATE
                y2_weight = VALUES(y2_weight),
                y3_weight = VALUES(y3_weight),
                first_boundary = VALUES(first_boundary),
                upper_second_boundary = VALUES(upper_second_boundary),
                lower_second_boundary = VALUES(lower_second_boundary),
                third_boundary = VALUES(third_boundary),
                max_failed_modules = VALUES(max_failed_modules),
                compensation_allowed = VALUES(compensation_allowed),
                compensation_min_mark = VALUES(compensation_min_mark),
                dissertation_min_mark = VALUES(dissertation_min_mark),
                resit_capped = VALUES(resit_capped),
                resit_capped_at = VALUES(resit_capped_at),
                pass_mark = VALUES(pass_mark)
                
        `;

        await db.query(sql, [
            programme_id,
            y2_weight,
            y3_weight,
            first_boundary,
            upper_second_boundary,
            lower_second_boundary,
            third_boundary,
            max_failed_modules,
            compensation_allowed,
            compensation_min_mark,
            dissertation_min_mark,
            resit_capped,
            resit_capped_at,
            pass_mark

        ]);

        res.redirect(`/classification/manageRules/${programme_id}`);

    } catch (err) {
        console.log(err);
        res.status(400).send("Error saving programme rules");
    }
});

/**
 * Post for deleting student from system
 */
router.post('/deleteStudent/:id', requireRole('classification'), async (req, res) => {
    const studentId = req.params.id;
    //Check programme is assigned to user - security
    const userId = req.session.user.id;
    const [students] = await db.query(`SELECT programme_id FROM students WHERE id = ?`, [studentId]);
    const programmeId = students[0].programme_id;

    if (!await checkProgrammeAuth(userId, programmeId, db)) {
        return res.status(403).send("Not authorised");
    }
    try {
        let sql = 'DELETE FROM students WHERE id = ?';
        await db.query(sql, [studentId]);
        return res.redirect('/classification/programmes');
    } catch (err) {
        console.log(err);
        return res.status(400).send("Error: Delete failed");
    }
});

/**
 * This page is for adding a student
 * Must check user is assigned to that programme
 */
router.get('/addStudent/:programmeId', requireRole('classification'), async (req, res) => {
    const programmeId = req.params.programmeId;
    //Check programme is assigned to user - security
    const userId = req.session.user.id;
    if (!await checkProgrammeAuth(userId, programmeId, db)) {
        return res.status(403).send("Not authorised");
    }
    let sql = `SELECT id, name FROM programmes WHERE id = ?`;
    const [programmes] = await db.query(sql, [programmeId]);
    const programme = programmes[0];

    res.render('addStudent', { programme });
});

/**
 * Post for adding student
 */
router.post('/addStudent/:programmeId', requireRole('classification'), async (req, res) => {
    const programmeId = req.params.programmeId;
    //Check programme is assigned to user - security
    const userId = req.session.user.id;
    if (!await checkProgrammeAuth(userId, programmeId, db)) {
        return res.status(403).send("Not authorised");
    }

    const {
        name,
        student_number,
        current_year
    } = req.body;

    let sql = `INSERT INTO students 
        (student_number, name, programme_id, current_year)
        VALUES (?, ?, ?, ?) `;
    await db.query(sql, [student_number, name, programmeId, current_year]);

    res.redirect(`/classification/programme/${programmeId}`);
});

/**
 * This page displays individual student information
 * Gets module information and students marks alongside students classification information
 * Must check user is assigned to this programme
 */
router.get('/student/:id', requireRole('classification'), async (req, res) => {
    const userId = req.session.user.id;
    const studentId = req.params.id;

    let sql = `SELECT * FROM students WHERE id = ?`;
    const [students] = await db.query(sql, [studentId]);

    const student = students[0];

    sql = `SELECT 
        m.name,
        m.credits,
        m.year,
        sm.mark,
        sm.is_resit
    FROM student_modules_marks sm
    JOIN modules m ON sm.module_id = m.id
    WHERE sm.student_id = ?`;
    const [modules] = await db.query(sql, [studentId]);

    //Check programme is assigned to user - security
    if (!await checkProgrammeAuth(userId, student.programme_id, db)) {
        return res.status(403).send("Not authorised");
    }

    sql = `SELECT * FROM classifications where student_id = ?`;
    const [results] = await db.query(sql, [studentId]);

    const result = results[0] || {
        y2_average: 0,
        y3_average: 0,
        final_average: 0,
        proposed_classification: 'N/A',
        reason: 'Not yet calculated'
    };

    res.render('viewStudent', { student, modules, result });
});

/**
 * Post for running classification - check user is assigned to programme
 * Doesn't change anything if classification is approved or overridden
 */
router.post('/run/:id', requireRole('classification'), async (req, res) => {
    const programmeId = req.params.id;
    const userId = req.session.user.id;
    //Check programme is assigned to user - security
    if (!await checkProgrammeAuth(userId, programmeId, db)) {
        return res.status(403).send("Not authorised");
    }
    //RETURN STUDENTS, PROGRAMME RULES, AND MARKS
    let sql = `SELECT * FROM students WHERE programme_id = ?`
    const [students] = await db.query(sql, [programmeId]);

    sql = `SELECT *
    FROM programme_rules
    WHERE programme_id = ? OR programme_id IS NULL
    ORDER BY programme_id IS NOT NULL DESC
    LIMIT 1`;
    const [rulesRows] = await db.query(sql, [programmeId]);

    const rules = rulesRows[0];
    try {
        for (const student of students) {
            sql = `SELECT 
        m.name,
        m.credits,
        m.year,
        sm.mark,
        sm.is_resit
        FROM student_modules_marks sm
        JOIN modules m ON sm.module_id = m.id
        WHERE sm.student_id = ?`;
            const [modules] = await db.query(sql, [student.id]);
            //check if already approved or overridden - dont change
            if (student.classification_status === 'Approved' || student.classification_status === 'Overridden') {
                continue;
            }

            //CHECK IF THEY HAVE MARKS -> IF THEY DO RUN CLASSIFY
            if (modules.length === 0) {
                sql = `INSERT INTO classifications 
                (student_id, y2_average, y3_average, final_average, proposed_classification, reason)
                VALUES (?, 0, 0, 0, NULL, 'Marks Not Entered')
                ON DUPLICATE KEY UPDATE
                y2_average = 0,
                y3_average = 0,
                final_average = 0,
                proposed_classification = NULL,
                reason = 'Marks Not Entered',
                calculated_at = CURRENT_TIMESTAMP`;
                await db.query(sql, [student.id]);
                continue;
            }
            const result = classifyStudent(modules, rules);
            //SAVE RESULT TO DATABASE
            sql = `INSERT INTO classifications
                (student_id, y2_average, y3_average, final_average, proposed_classification, reason)
                 VALUES (?, ?, ?, ?, ?, ?)
                ON DUPLICATE KEY UPDATE
                y2_average = VALUES(y2_average),
                y3_average = VALUES(y3_average),
                final_average = VALUES(final_average),
                proposed_classification = VALUES(proposed_classification),
                reason = VALUES(reason),
                calculated_at = CURRENT_TIMESTAMP`;
            await db.query(sql, [student.id, result.y2_avg, result.y3_avg, result.final_avg, result.classification, result.reason]);

            sql=`UPDATE students
             SET classification_status = 'Calculated'
             WHERE id = ?`;
            await db.query(sql, [student.id]);
        }
    } catch (err) {
        console.error(err);
        res.status(500).send("Database error");
    }
    //REDIRECT BACK TO PREVIOUSE PAGE
    res.redirect(`/classification/programme/${programmeId}`);
});

/**
 * Post for approving classification, checks assignment
 */
router.post('/approve/:id', requireRole('classification'), async (req, res) => {
    const classificationId = req.params.id;
    const { approval_reason } = req.body;

    const [results] = await db.query(`SELECT * FROM classifications WHERE id = ?`, [classificationId]);
    const result = results[0];

    const [students] = await db.query(`SELECT * FROM students WHERE id = ?`, [result.student_id]);
    const student = students[0];
    const userId = req.session.user.id;
    if (!await checkProgrammeAuth(userId, student.programme_id, db)) {
        return res.status(403).send("Not authorised");
    }

    await db.query(`UPDATE classifications SET reason = ? WHERE student_id = ?`,[approval_reason, student.id]);

    await db.query(`UPDATE students
        SET final_classification = ?, classification_status = 'Approved'
        WHERE id = ?`, [result.proposed_classification, student.id]);

    res.redirect(`/classification/student/${student.id}`);
});

/**
 * Page for overriding a classification, user must enter reason and new grade
 * User must be assigned to programme
 */
router.get('/override/:id', requireRole('classification'), async (req, res) => {
    const classificationId = req.params.id;
    const userId = req.session.user.id;

    const [results] = await db.query(`SELECT * FROM classifications WHERE id = ?`, [classificationId]);
    const result = results[0];

    // Get student to find programme
    const [students] = await db.query(`SELECT * FROM students WHERE id = ?`, [result.student_id]);
    const student = students[0];

    // Check programme is assigned to user
    if (!await checkProgrammeAuth(userId, student.programme_id, db)) {
        return res.status(403).send("Not authorised");
    }
    res.render('overrideClassification', { result });
});

/**
 * Post for overriding classification
 */
router.post('/override/:id', requireRole('classification'), async (req, res) => {
    const classificationId = req.params.id;
    const userId = req.session.user.id;
    const { overridden_classification, reason } = req.body;

    const [results] = await db.query(`SELECT * FROM classifications WHERE id = ?`, [classificationId]);
    const result = results[0];
    // Get student to find programme
    const [students] = await db.query(`SELECT * FROM students WHERE id = ?`, [result.student_id]);
    const student = students[0];

    // Check programme is assigned to user
    if (!await checkProgrammeAuth(userId, student.programme_id, db)) {
        return res.status(403).send("Not authorised");
    }

    // Save to override audit table
    let sql=`INSERT INTO classification_overrides 
            (student_id, original_classification, overridden_classification, reason, overridden_by)
        VALUES (?, ?, ?, ?, ?)`;
    await db.query(sql, [result.student_id, result.proposed_classification, overridden_classification, reason, userId]);

    // Update the classification status
    sql=`UPDATE classifications SET reason = ? WHERE id = ?`;
    await db.query(sql, [reason, classificationId]);

    // Update final classification
    sql=`UPDATE students
        SET final_classification = ?, classification_status = 'Overridden'
        WHERE id = ?`;
    await db.query(sql, [overridden_classification, student.id]);

    res.redirect(`/classification/student/${result.student_id}`);
});

export default router;