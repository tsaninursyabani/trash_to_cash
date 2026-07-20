const cron = require('node-cron');
const { resetSeason } = require('../services/seasonService');

cron.schedule('0 0 1 * *', async () => {
  console.log('Reset season berjalan...');
  await resetSeason();
});