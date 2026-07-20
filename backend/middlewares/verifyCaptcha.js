const axios = require('axios');

const verifyCaptcha = async (req, res, next) => {
  try {
    // bypass dev
    if (process.env.ENABLE_CAPTCHA !== 'true') {
      return next();
    }

    const captchaToken = req.body.captchaToken;

    if (!captchaToken) {
      return res.status(400).json({
        success: false,
        message: 'Captcha wajib diisi'
      });
    }

    const params = new URLSearchParams();
    params.append('secret', process.env.TURNSTILE_SECRET);
    params.append('response', captchaToken);

    const response = await axios.post(
      'https://challenges.cloudflare.com/turnstile/v0/siteverify',
      params,
      {
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded'
        }
      }
    );

    if (!response.data.success) {
      return res.status(400).json({
        success: false,
        message: 'Captcha tidak valid'
      });
    }

    next();

  } catch (error) {
    console.error('Captcha error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Verifikasi captcha gagal'
    });
  }
};

module.exports = verifyCaptcha;