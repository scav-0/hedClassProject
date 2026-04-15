import db from "./db.js";

import bcrypt from 'bcrypt';

async function createUser(name, email, password, role) {
    

    try {
        const hashedPassword = await bcrypt.hash(password, 10);

        await db.query(
            "INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, ?)",
            [name, email, hashedPassword, role]
        );

        console.log("User inserted successfully");
    } catch (err) {
        console.log("Error inserting user:", err);
    }
}

createUser("Gus Fring", "lospollos@hotmail.com", "password123", "registry");

createUser("Walter White", "walterwhite@gmail.com", "iknock45", "classification")