import { createApp } from './app.js';
import { config } from './config.js';

const app = createApp();

app.listen(config.port, () => {
  console.log(`Server TemuIn berjalan di http://localhost:${config.port}`);
  console.log(`Cek kesehatan : http://localhost:${config.port}/health`);
  console.log(`REST API      : http://localhost:${config.port}/api`);
});
