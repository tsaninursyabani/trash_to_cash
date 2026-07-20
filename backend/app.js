require('dotenv').config();
require('./jobs/seasonJob');
const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const morgan = require('morgan');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const path = require('path');

// Import routes
const authRoutes = require('./routes/authRoutes');
const userRoutes = require('./routes/userRoutes');
const sampahRoutes = require('./routes/sampahRoutes');
const transaksiRoutes = require('./routes/transaksiRoutes');
const authAdminRoutes = require('./routes/authAdminRoutes')
const adminRoutes = require('./routes/adminRoutes');
const leaderboardRoutes = require('./routes/leaderboardRoutes');
const seasonRoutes = require('./routes/seasonRoutes');

// Initialize Express app
const app = express();

// =======================
// MIDDLEWARE
// =======================

// Security
app.use(
  helmet({
    contentSecurityPolicy: false,
    crossOriginEmbedderPolicy: false,
  })
);
app.use(cors({
  origin: process.env.CORS_ORIGIN || '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
  message: 'Too many requests from this IP, please try again later'
});
app.use(limiter);

// Body parsing
app.use(bodyParser.json({ limit: '10kb' }));
app.use(bodyParser.urlencoded({ extended: true, limit: '10kb' }));

// Logging
if (process.env.NODE_ENV === 'development') {
  app.use(morgan('dev'));
}

// Static files
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// =======================
// ROUTES
// =======================

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.status(200).json({
    status: 'success',
    message: 'API is working',
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV || 'development'
  });
});

app.get('/api/config/captcha', (req, res) => {
  res.json({
    success: true,
    siteKey: process.env.TURNSTILE_SITE_KEY,
    enabled: process.env.ENABLE_CAPTCHA === 'true'
  });
});

app.get('/api/captcha-page', (req, res) => {
  const siteKey = process.env.TURNSTILE_SITE_KEY;

  res.send(`
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">

<script
  src="https://challenges.cloudflare.com/turnstile/v0/api.js"
  async
  defer>
</script>

<style>
html, body{
  margin:0;
  padding:0;
  width:100%;
  height:100%;
  background:transparent;
  overflow:hidden;

  display:flex;
  justify-content:center;
  align-items:center;
}

.turnstile-wrapper{
  width:100%;
  display:flex;
  justify-content:center;
  align-items:center;
}

/* Mengecilkan widget */
.turnstile-scale{
  transform: scale(0.82);
  transform-origin: center;
}
</style>
</head>

<body>

<div class="turnstile-wrapper">
  <div class="turnstile-scale">
    <div
      class="cf-turnstile"
      data-sitekey="${siteKey}"
      data-size="normal"
      data-theme="light"
      data-callback="onSuccess">
    </div>
  </div>
</div>

<script>
function onSuccess(token){
   if(window.flutter_inappwebview){
      window.flutter_inappwebview.callHandler(
        'captchaSuccess',
        token
      );
   }
}
</script>

</body>
</html>
`);
});

// API Routes User
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/sampah', sampahRoutes);
app.use('/api/transaksi', transaksiRoutes);

// API Routes Admin
app.use('/api/auth', authAdminRoutes);
app.use('/api/admin', adminRoutes)
app.use('/api/transaksi-admin', adminRoutes);


app.use('/api/leaderboard', leaderboardRoutes);
app.use('/api/season', seasonRoutes);

// =======================
// ERROR HANDLING
// =======================

// 404 Handler
app.all('*', (req, res) => {
  res.status(404).json({
    status: 'fail',
    message: `Can't find ${req.originalUrl} on this server`
  });
});

// Global error handler
app.use((err, req, res, next) => {
  console.error(err.stack);

  const statusCode = err.statusCode || 500;
  const message = err.message || 'Internal Server Error';

  res.status(statusCode).json({
    status: 'error',
    message,
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack })
  });
});

// =======================
// SERVER
// =======================

const PORT = process.env.PORT || 5000;
const HOST = process.env.HOST || '0.0.0.0';

const server = app.listen(PORT, HOST, () => {
  console.log(`Server running in ${process.env.NODE_ENV || 'development'} mode`);
  console.log(`Listening on http://${HOST}:${PORT}`);
});

// Handle unhandled rejections
process.on('unhandledRejection', (err) => {
  console.error('UNHANDLED REJECTION! 💥 Shutting down...');
  console.error(err.name, err.message);
  server.close(() => process.exit(1));
});

// Handle uncaught exceptions
process.on('uncaughtException', (err) => {
  console.error('UNCAUGHT EXCEPTION! 💥 Shutting down...');
  console.error(err.name, err.message);
  server.close(() => process.exit(1));
});

module.exports = app;