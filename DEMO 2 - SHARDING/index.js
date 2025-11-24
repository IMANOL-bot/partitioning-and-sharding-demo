const express = require('express');
const sql = require('mssql');

const app = express();
app.use(express.json());

// Conexión a SHARD A
const shardA = new sql.ConnectionPool({
    user: 'sa',
    password: '123',  // <-- pon tu password real si es distinto
    server: 'localhost',
    database: 'ShardA',
    trustServerCertificate: true
}).connect();

// Conexión a SHARD B
const shardB = new sql.ConnectionPool({
    user: 'sa',
    password: '123',  // <-- tu password real
    server: 'localhost',
    database: 'ShardB',
    trustServerCertificate: true
}).connect();

// Lógica del sharding: pares → A, impares → B
function getShard(id) {
    return id % 2 === 0 ? shardA : shardB;
}

// Endpoint GET /usuarios/:id
app.get('/usuarios/:id', async (req, res) => {
    const id = parseInt(req.params.id);
    const pool = await getShard(id);

    const result = await (await pool).request()
        .input("id", sql.Int, id)
        .query("SELECT * FROM Usuarios WHERE UsuarioId = @id");

    res.send({
        shard: (id % 2 === 0) ? "ShardA" : "ShardB",
        data: result.recordset[0] ?? null
    });
});

// Iniciar servidor
app.listen(3000, () => {
    console.log("API de Sharding corriendo en http://localhost:3000");
});
