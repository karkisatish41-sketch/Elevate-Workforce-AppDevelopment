import express from 'express';
import path from 'path';
import { createServer as createViteServer } from 'vite';
import { initializeDatabase } from './server/config/db';
import { DBStore } from './server/db';
import apiRoutes from './server/routes';

const isProd = process.env.NODE_ENV === 'production';
const PORT = 3000;

async function startServer() {
  const app = express();
  app.use(express.json({ limit: '15mb' }));
  app.use(express.urlencoded({ limit: '15mb', extended: true }));

  // 1. Initialize databases
  await initializeDatabase();
  // Prime local state store as a highly resilient backup fallback
  await DBStore.load();

  // 2. Register MVC Central Router
  app.use('/api', apiRoutes);

  // -------------------------------------------------------------
  // VITE SERVICE MOUNTING & PRODUCTION SPA ROUTING
  // -------------------------------------------------------------
  if (!isProd) {
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distPath = path.join(process.cwd(), 'dist');
    app.use(express.static(distPath));
    app.get('*', (req, res) => {
      res.sendFile(path.join(distPath, 'index.html'));
    });
  }

  app.listen(PORT, '0.0.0.0', () => {
    console.log(`Elevate Workforce Solutions MVC server running on http://0.0.0.0:${PORT}`);
  });
}

startServer();
