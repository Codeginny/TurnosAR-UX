// Arranque del servidor en el deploy: si la base está vacía, carga los datos de demostración una vez.
const { execSync } = require('child_process');
const { Pool } = require('pg');

(async () => {
  const pool = new Pool({ connectionString: process.env.DATABASE_URL, ssl: process.env.DB_SSL === 'false' ? false : { rejectUnauthorized: false } });
  for (let intento = 1; intento <= 30; intento++) {
    try {
      const { rows } = await pool.query('SELECT count(*)::int AS n FROM profesionales');
      if (rows[0].n === 0) execSync('node seed.js', { stdio: 'inherit' });
      break;
    } catch (e) {
      console.log(`Esperando la base (${intento}/30): ${e.message}`);
      await new Promise((r) => setTimeout(r, 2000));
    }
  }
  await pool.end();
  require('./index.js');
})();
