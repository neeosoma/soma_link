window.SOMA_CONFIG = {
  ENV: 'prod',
  WHISPER_LIVE: true,
  // Owner confirmed safety SQL applied; live cross-account verification is next.
  WHISPER_SAFETY_LIVE: true,
  SUPABASE_URL: 'https://acwekuahvcfubzxcxwcb.supabase.co',
  SUPABASE_KEY: 'sb_publishable_eU81x9cYeRoMXuf0YDatrA_1Z7D9u08',
  // Bucket с аудио D3F3KT (private). Подпись — client-side через
  // Storage SDK + RLS-политика d3f3kt_anon_select (edge-functions
  // не отвечают в этом проекте).
  D3F3KT_BUCKET: 'NEEOSOMA - D3F3KT',
  BOT_LINK: 'https://t.me/neeosoma_game_bot/play',
  STARS_FUNCTION_URL: 'https://acwekuahvcfubzxcxwcb.supabase.co/functions/v1/soma-stars'
};
