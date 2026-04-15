
export async function checkProgrammeAuth(userId, programmeId, db) {
    const [auth] = await db.query(`SELECT * FROM assignments WHERE user_id = ? AND programme_id = ?`, [userId, programmeId]);
    return (auth.length > 0);
}

export function requireRole(role) {
    return (req, res, next) => {
        if (!req.session.user) {
            return res.redirect('/');
        }

        if (req.session.user.role !== role) {
            return res.status(403).send("Permission denied");
        }

        next();
    };
}