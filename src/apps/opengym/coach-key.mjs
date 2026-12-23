// openGym only takes the AI Coach key in its admin page. This saves the key from
// Infisical at every start, with openGym's own encryption.
const token = (process.env.ANTHROPIC_API_KEY || '').trim();

try {
  const coach = await import('/app/coach/config.js');
  const saved = coach.authFor(coach.load(), 'anthropic');
  const current = saved?.data ? coach.decrypt(saved.data)?.token : null;

  if (token && token !== current) {
    coach.saveAuth('anthropic', {
      type: 'apikey',
      account: 'Infisical',
      data: coach.encrypt({ token }),
      connectedAt: new Date().toISOString(),
    });
    console.log('coach-key: saved the Anthropic key');
  }

  // 'fixture' means the Coach was never set up. Later choices in the app are kept.
  if (token && coach.load().provider === 'fixture') {
    coach.save({ provider: 'anthropic', enabled: true });
    console.log('coach-key: turned on the Coach with Anthropic');
  }
} catch (error) {
  // openGym must start without the Coach too.
  console.error('coach-key: could not save the key:', error.message);
}
