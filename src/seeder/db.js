import mysql from 'mysql2/promise';

const db = mysql.createPool({
    host: 'localhost',
    user: 'root',
    password: '',
    database: '40495360',  // DB name
    port: '3306' 
});

db.getConnection((err)=> {
    if(err) throw err;
});

export default db;