import db from '../seeder/db.js';
import express from "express";
const router = express.Router()

/**
 * Gets a students marks and modules for the rest api
 */
router.get('/students/:id/marks', async (req, res) => {
    let sqlQuery = `SELECT m.name, m.credits, m.year, sm.mark, sm.is_resit
        FROM student_modules_marks sm
        JOIN modules m ON sm.module_id = m.id
        WHERE sm.student_id = ?`;
    const [marks] = await db.query(sqlQuery, [req.params.id]);
    res.json(marks);
});

/**
 * Post for adding marks to the database
 */
router.post('/students/:id/marks', async (req, res) => {
    const { module_id, mark, is_resit } = req.body;
    let sqlQuery = `INSERT INTO student_modules_marks (student_id, module_id, mark, is_resit)
        VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE mark = VALUES(mark), is_resit = VALUES(is_resit)`;
    await db.query(sqlQuery, [req.params.id, module_id, mark, is_resit || 0]);
    res.json({ success: true, message: 'Mark saved' });
});

/**
 * Delete for deleting marks
 */
router.delete('/students/:id/marks/:module_id', async (req, res) => {
    let sqlQuery = `DELETE FROM student_modules_marks 
        WHERE student_id = ? AND module_id = ?`;
    await db.query(sqlQuery, [req.params.id, req.params.module_id]);
    res.json({ success: true, message: 'Mark deleted' });
});

export default router;