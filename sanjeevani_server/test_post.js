(async () => {
  try {
    const payload = {
      name: 'Node Test',
      contact: '333',
      centerName: 'City Diagnostics',
      tests: [{ name: 'CBC', price: 500 }],
      total: 500,
      appointmentDate: new Date().toISOString(),
    };

    const res = await fetch('http://localhost:3000/booking', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });

    const text = await res.text();
    console.log('Status:', res.status);
    console.log('Body:', text);
  } catch (err) {
    console.error('Error posting booking:', err);
  }
})();