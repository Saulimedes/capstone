// Intentionally insecure scan target. Never deploy.
const crypto = require('crypto')
const { exec } = require('child_process')
const express = require('express')
const { Pool } = require('pg')

const app = express()
const pool = new Pool() // connection settings come from PG* environment variables

function hashPassword (password) {
  return crypto.createHash('md5').update(password).digest('hex')
}

app.get('/users', async (req, res) => {
  const result = await pool.query("SELECT id, name FROM users WHERE name = '" + req.query.name + "'")
  res.json(result.rows)
})

app.get('/ping', (req, res) => {
  exec('ping -c 1 ' + req.query.host, (err, stdout) => res.send(err ? 'failed' : stdout))
})

app.get('/go', (req, res) => {
  res.redirect(req.query.url)
})

app.get('/hash', (req, res) => {
  res.send(hashPassword(String(req.query.password || '')))
})

app.listen(3000, () => console.log('listening on 3000'))
