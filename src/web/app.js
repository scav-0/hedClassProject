import express from 'express';
import bcrypt from 'bcrypt';
const app = express();
import db from '../seeder/db.js';

import sessions from 'express-session';
import registryRoutes from './registryRoutes.js';
import classificationRoutes from './classificationRoutes.js';

app.use(express.urlencoded({ extended: true }));

const oneHour = 1000 * 60 * 60 * 1;

app.use(sessions({
    secret: 'thisIsTHESecret', 
    saveUninitialized: false,
    cookie : { maxAge : oneHour , sameSite: true, httpOnly: true},
    resave: false
    })
);

app.set('view engine', 'ejs');


app.use(express.static('./40495360/src/web/public'));
app.set('views', './40495360/src/web/views');
app.use('/registry', registryRoutes);
app.use('/classification', classificationRoutes);

import apiRouter from '../api/server.js';
app.use('/api', apiRouter);

app.get('/',(req,res) => {
    if (req.session.user) {
        return res.redirect('/dashboard');
    }
    return res.render('login');
    
});

app.post('/', async (req, res) => {
    const userEmail = req.body.emailField;
    const userPassword = req.body.passwordField;
    const checkUser = `SELECT * FROM users WHERE email = ? `;
    
    try{
        const checkUser = `SELECT * FROM users WHERE email = ? `;
        const [rows] = await db.query(checkUser, [userEmail]);

        if(rows.length > 0){
            const isMatch = await bcrypt.compare(userPassword, rows[0].password);
                if(isMatch){
                req.session.user = {
                    id: rows[0].id,
                    name: rows[0].name,
                    email: rows[0].email,
                    role: rows[0].role
                };
                return res.redirect('/dashboard');                
                }else{
                    return res.send(`incorrect password <a href="/">back</a>`);
                }
            }else{
                return res.send(`accessed denied <a href="/">back</a>`);
        }
    }catch(err){
        res.status(500).send(err);
    }
});

app.get('/dashboard', (req, res) => {
    if(!req.session.user){
        return res.redirect('/');
    }
    const role = req.session.user.role;

    if (role === 'registry') {
        return res.redirect('/registry/dashboard');
    } else if (role === 'classification') {
        return res.redirect('/classification/dashboard');
    } else {
        return res.status(403).send("Permission error");
    }
});

app.get('/logout', (req, res) => {
    req.session.destroy();
    res.redirect('/');
});

app.use((req, res) => {
    res.status(404).render('404');
});



app.listen(3000, () => {
    console.log('Server on port 3000');
});

