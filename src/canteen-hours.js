// Canteen hours are decided by the college clock on the server, never by a
// student's device clock.
function collegeClock() {
  const parts = new Intl.DateTimeFormat('en-GB', {
    timeZone: process.env.COLLEGE_TIMEZONE || 'Asia/Kolkata',
    hour: '2-digit',
    minute: '2-digit',
    hourCycle: 'h23',
  }).formatToParts(new Date());
  const hour = parts.find((p) => p.type === 'hour').value;
  const minute = parts.find((p) => p.type === 'minute').value;
  return `${hour}:${minute}`;
}

function isWithinHours(now, opensAt, closesAt) {
  const start = String(opensAt).slice(0, 5);
  const end = String(closesAt).slice(0, 5);
  if (start <= end) return now >= start && now < end;
  return now >= start || now < end; // crosses midnight
}

module.exports = { collegeClock, isWithinHours };
