const express = require('express');
const bodyParser = require('body-parser');
const bcrypt = require('bcryptjs');
const db = require('./db');

const app = express();
app.use(bodyParser.json());

// ----------------------- Signup -----------------------
app.post('/signup', async (req, res) => {
  try {
    const { email, password, phone_number } = req.body;

    const [existing] = await db.query('SELECT id FROM users WHERE email = ?', [email]);
    if (existing.length > 0) {
      return res.status(400).send({ message: 'Email already registered' });
    }

    const hashedPassword = bcrypt.hashSync(password, 8);

    const [result] = await db.query(
      'INSERT INTO users (email, password, phone_number) VALUES (?, ?, ?)',
      [email, hashedPassword, phone_number]
    );

    res.send({ message: 'User registered successfully!', userId: result.insertId });
  } catch (err) {
    res.status(500).send({ message: 'Error registering user', error: err });
  }
});


// ----------------------- Login -----------------------
app.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const [rows] = await db.query('SELECT * FROM users WHERE email = ?', [email]);

    if (rows.length === 0)
      return res.status(401).send({ message: 'Invalid credentials' });

    const user = rows[0];
    if (!bcrypt.compareSync(password, user.password))
      return res.status(401).send({ message: 'Invalid credentials' });

    res.send({ message: 'Login successful', id: user.id });
  } catch (err) {
    res.status(500).send({ message: 'Database error', error: err });
  }
});

// ----------------------- Contacts -----------------------

// Add contact with relation
app.post('/contacts', async (req, res) => {
  try {
    const { user_id, name, email, phone, profile_pic, relation } = req.body;

    const [result] = await db.query(
      'INSERT INTO contacts (user_id, name, email, phone, profile_pic) VALUES (?, ?, ?, ?, ?)',
      [user_id, name, email, phone, profile_pic]
    );

    const contactId = result.insertId;

    if (relation) {
      await db.query(
        'INSERT INTO relations (user_id, contact_id, relation) VALUES (?, ?, ?)',
        [user_id, contactId, relation]
      );
    }

    res.send({ message: 'Contact added successfully', contact_id: contactId });
  } catch (err) {
    res.status(500).send({ message: 'Error adding contact', error: err });
  }
});

// Get all contacts for a user (with relation)
app.get('/contacts/:user_id', async (req, res) => {
  try {
    const user_id = req.params.user_id;
    const [rows] = await db.query(
      `SELECT c.id, c.user_id, c.name, c.email, c.phone, c.profile_pic, r.relation
       FROM contacts c
       LEFT JOIN relations r ON c.id = r.contact_id AND c.user_id = r.user_id
       WHERE c.user_id = ?`,
      [user_id]
    );
    res.send(rows);
  } catch (err) {
    res.status(500).send({ message: 'Error fetching contacts', error: err });
  }
});

// Get single contact by ID (with relation)
app.get('/contacts/detail/:id', async (req, res) => {
  try {
    const contactId = req.params.id;
    const [rows] = await db.query(
      `SELECT c.id, c.user_id, c.name, c.email, c.phone, c.profile_pic, r.relation
       FROM contacts c
       LEFT JOIN relations r ON c.id = r.contact_id AND c.user_id = r.user_id
       WHERE c.id = ?`,
      [contactId]
    );

    if (rows.length === 0) return res.status(404).send({ message: 'Contact not found' });

    res.send(rows[0]);
  } catch (err) {
    res.status(500).send({ message: 'Error fetching contact', error: err });
  }
});

// Update contact with relation
app.put('/contacts/:id', async (req, res) => {
  try {
    const id = req.params.id;
    const { name, email, phone, profile_pic, relation, user_id } = req.body;

    await db.query(
      'UPDATE contacts SET name = ?, email = ?, phone = ?, profile_pic = ? WHERE id = ?',
      [name, email, phone, profile_pic, id]
    );

    // Update or insert relation
    const [relRows] = await db.query(
      'SELECT * FROM relations WHERE user_id = ? AND contact_id = ?',
      [user_id, id]
    );

    if (relRows.length > 0) {
      await db.query(
        'UPDATE relations SET relation = ? WHERE user_id = ? AND contact_id = ?',
        [relation, user_id, id]
      );
    } else if (relation) {
      await db.query(
        'INSERT INTO relations (user_id, contact_id, relation) VALUES (?, ?, ?)',
        [user_id, id, relation]
      );
    }

    res.send({ message: 'Contact updated successfully' });
  } catch (err) {
    res.status(500).send({ message: 'Error updating contact', error: err });
  }
});

// Delete contact (and relation)
app.delete('/contacts/:id', async (req, res) => {
  try {
    const id = req.params.id;

    await db.query('DELETE FROM relations WHERE contact_id = ?', [id]);
    await db.query('DELETE FROM contacts WHERE id = ?', [id]);

    res.send({ message: 'Contact deleted successfully' });
  } catch (err) {
    res.status(500).send({ message: 'Error deleting contact', error: err });
  }
});

// ----------------------- Favorites -----------------------
//add
app.post('/favorites', async (req, res) => {
  try {
    const { user_id, contact_id } = req.body;
    await db.query('INSERT INTO favorites (user_id, contact_id) VALUES (?, ?)', [
      user_id,
      contact_id,
    ]);
    res.send({ message: 'Contact marked as favorite' });
  } catch (err) {
    res.status(500).send({ message: 'Error adding favorite', error: err });
  }
});
//remove
app.delete('/favorites', async (req, res) => {
  try {
    const { user_id, contact_id } = req.body;
    await db.query('DELETE FROM favorites WHERE user_id = ? AND contact_id = ?', [
      user_id,
      contact_id,
    ]);
    res.send({ message: 'Contact unmarked as favorite' });
  } catch (err) {
    res.status(500).send({ message: 'Error removing favorite', error: err });
  }
});
//get all
app.get('/favorites/:userId', async (req, res) => {
  try {
    const userId = req.params.userId;
    const [rows] = await db.query(
      'SELECT contact_id FROM favorites WHERE user_id = ?',
      [userId]
    );
    res.json(rows.map(r => r.contact_id));
  } catch (err) {
    res.status(500).send({ message: 'Error fetching favorites', error: err });
  }
});

// ----------------------- Start server -----------------------
app.listen(3000, () => {
  console.log('🚀 Server running on http://localhost:3000');
});
