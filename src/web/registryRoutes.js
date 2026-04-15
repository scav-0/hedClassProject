import express from "express";
const router = express.Router()

import db from "../seeder/db.js";

import { requireRole } from "./middleware.js";

import bcrypt from 'bcrypt';

/**
 * Dashboard for registry user
 * Gets stats of total prgrammes, assigned vs unassigned and total classification officers
 */
router.get('/dashboard', requireRole('registry'), async (req, res) => {
    try {
        const [[totalProgrammes]] = await db.query("SELECT COUNT(*) AS count FROM programmes");

        const [[assignedProgrammes]] = await db.query("SELECT COUNT(*) AS count FROM assignments");

        const [[unassignedProgrammes]] = await db.query(`SELECT COUNT(*) AS count 
             FROM programmes p
             LEFT JOIN assignments a ON p.id = a.programme_id
             WHERE a.programme_id IS NULL`);

        const [[totalOfficers]] = await db.query("SELECT COUNT(*) AS count FROM users WHERE role = 'classification'");

        res.render('registryDashboard', {
            user: req.session.user,
            stats: {
                total: totalProgrammes.count,
                assigned: assignedProgrammes.count,
                unassigned: unassignedProgrammes.count,
                officers: totalOfficers.count
            }
        });

    } catch (err) {
        console.log(err);
        res.status(500).send("Error loading dashboard");
    }
});

/**
 * This page is for viewing and managing programmes
 */
router.get('/manageProgrammes',requireRole('registry'), async (req,res) => {
    const programmesql = 'SELECT * FROM programmes';
    try{
        const [programmes] = await db.query(programmesql);

        res.render('manageProgrammes',{ programmes });
    }catch(err){
        console.log(err);
        res.status(407).send("Database Error");
    }


});

/**
 * This page is for editing a programme
 */
router.get('/editProgramme/:eid',requireRole('registry'), async (req, res) => {
    
    const programmeId = req.params.eid;

    const oneProgrammesql = `SELECT * FROM programmes WHERE id = ?`;
    const [rows] = await db.query(oneProgrammesql, [programmeId]);
    const programme = rows[0];
    res.render('programmeUpdate', { programme });
});

/**
 * Post for updating a programme
 */
router.post('/updateProgramme/:id', async (req, res) => {
    const { award_type, name, pathway, academic_year } = req.body;

    await db.query(`
        UPDATE programmes
        SET award_type = ?, name = ?, pathway = ?, academic_year = ?
        WHERE id = ?
    `, [award_type, name, pathway || null, academic_year, req.params.id]);

    res.redirect('/registry/manageProgrammes');
});

/**
 * Post for deleting a programme from the database
 */
router.post('/deleteProgramme/:id', requireRole('registry'), async (req, res) => {
    const programmeId = req.params.id;
    try {
        await db.query("DELETE FROM programmes WHERE id = ?", [programmeId]);
        return res.redirect('/registry/manageProgrammes');
    } catch (err) {
        console.log(err);
        return res.status(500).send("Delete failed");
    }
});

/**
 * This page displays classification officer information and allows edit or delete
 */
router.get('/officerManagement',requireRole('registry'), async (req,res) => {
    
    const officersql = `SELECT * FROM users WHERE role = 'classification'`;
    const [users] = await db.query(officersql);
    res.render('officerManagement', { users });
})

/**
 * Page for editing classification officer information
 */
router.get('/editOfficers/:eid',requireRole('registry'), async (req, res) => {
    const userId = req.params.eid;
    const oneOfficersql = `SELECT * FROM users WHERE id = ?`;
    const [rows] = await db.query(oneOfficersql, [userId]);
    const user = rows[0];
    res.render('officerUpdate', { user });
});

/**
 * Post for editing officer information
 */
router.post('/editOfficers', requireRole('registry'), async (req, res) => {
    const { id_field, name_field, password_field } = req.body;

    try {
        let sql = "UPDATE users SET name = ?";
        let params = [name_field];

        
        if (password_field && password_field.trim() !== "") {
            const hashedPassword = await bcrypt.hash(password_field, 10);
            sql += ", password = ?";
            params.push(hashedPassword);
        }

        sql += " WHERE id = ?";
        params.push(id_field);

        await db.query(sql, params);

        res.send(`
            <p>The user with id ${id_field} has been updated.</p>
            <p><a href='/officerManagement'>Back to officer management</a></p>
        `);

    } catch (err) {
        console.log(err);
        res.status(500).send("Update failed");
    }
});

/**
 * Post for deleting a classification officer
 * CHEKC IF NOT REGISTRY
 */
router.post('/deleteOfficer/:id', requireRole('registry'), async (req, res) => {
    const userId = req.params.id;
    
     try {
        const [users] = await db.query('SELECT * FROM users WHERE id = ?', [userId]);

        if (users.length === 0) {
            return res.status(402).send("User not found");
        }

        if (users[0].role.toLowerCase() !== "classification") {
            return res.status(403).send("Not Authorised");
        }
        await db.query("DELETE FROM assignments WHERE user_id = ?", [userId]);
        await db.query("DELETE FROM users WHERE id = ?", [userId]);

        return res.redirect('/registry/officerManagement');

    } catch (err) {
        console.log(err);
        return res.status(500).send("Delete failed");
    }
});

/**
 * Page for adding an officer
 */
router.get('/addOfficer', requireRole('registry'), (req, res) => {
    res.render('addOfficer');
});

/**
 * Post for adding officer, tests email format and encrypts password
 */
router.post('/addOfficer', requireRole('registry'), async (req, res) => {
    const { name, email, password } = req.body;

    if (!name || !email || !password) {
        return res.send("All fields are required");
    }

    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
        return res.send("Invalid email format");
    }

    try {
        
        const hashedPassword = await bcrypt.hash(password, 10);
        const sql = `
            INSERT INTO users (name, email, password, role)
            VALUES (?, ?, ?, ?)
        `;

        await db.query(sql, [name, email, hashedPassword, 'classification']);

        return res.redirect('/registry/officerManagement');

    } catch (err) {
        console.log(err);

        if (err.code === 'ER_DUP_ENTRY') {
            return res.send("Email already exists <a href='/addOfficer'>back</a>");
        }

        return res.status(500).send("Error creating officer <a href='/addOfficer'>back</a>");
    }
});

/**
 * Page for adding a programme
 */
router.get('/addProgramme', requireRole('registry'), (req, res) => {
    res.render('addProgramme');
});

/**
 * Post for adding programme
 */
router.post('/addProgramme', requireRole('registry'), async (req, res) => {
    const { name, academic_year, pathway, award_type } = req.body;

    try {
        const sql = `INSERT INTO programmes (name, academic_year, pathway, award_type)
            VALUES (?, ?, ?, ?)`;

        await db.query(sql, [
            name,
            academic_year,
            pathway,
            award_type
        ]);

        return res.redirect('/registry/manageProgrammes');

    } catch (err) {
        console.log(err);
        return res.status(500).send("Error creating programme");
    }
});


/**
 * Page for assigning officer to programme
 */
router.get('/assignOfficers', requireRole('registry'), async (req, res) => {
    try {
        // all programmes + assigned user (if any)
        const sql = `SELECT 
                p.id AS programme_id,
                p.name AS programme_name,
                u.id AS user_id,
                u.name AS user_name
            FROM programmes p
            LEFT JOIN assignments a ON p.id = a.programme_id
            LEFT JOIN users u ON a.user_id = u.id`;

        const [programmes] = await db.query(sql);

        // classification users for dropdown
        const [users] = await db.query("SELECT id, name FROM users WHERE role = 'classification'");

        res.render('officerAssignment', { programmes, users });

    } catch (err) {
        console.log(err);
        res.status(500).send("Error loading assignment page");
    }
});

/**
 * Post for assigning officer
 */
router.post('/assignOfficer', requireRole('registry'), async (req, res) => {
    const { programme_id, user_id } = req.body;

    try {
        const sql = `INSERT INTO assignments (programme_id, user_id)
            VALUES (?, ?)
            ON DUPLICATE KEY UPDATE
            user_id = VALUES(user_id)`;

        await db.query(sql, [programme_id, user_id]);

        res.redirect('/registry/assignOfficers');

    } catch (err) {
        console.log(err);
        res.status(500).send("Assignment failed");
    }
});

export default router;