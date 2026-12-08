// ═══ Занятие 2026-12-08 · 3.3 Объекты — рассказ 2/3 ═══
// Пиши решение там, где «✍️ твой код». Сохрани (Ctrl+S) и напиши в чат «готово».
// Запустить самому: node "Практика/2026-12-08.js"

// ─── Задача 1 · 🌿 · 3.3 ─────────────────────
// Оставь только те поля, где значение не null.
// Ожидаю: { name: 'Оля', city: 'Казань' }
{
  const profile = { name: 'Оля', phone: null, city: 'Казань' };

  // ✍️ твой код:
  const result = Object.fromEntries(Object.entries(profile).filter(([name, string]) => string != null))

  console.log('Задача 1:', result);
  // ✅ верно — filter + != null (отсекает и null, и undefined). Ненужный ключ: ([, value]) или ([_, value]); string → лучше value
}

// ─── Задача 2 · 🌿 · 3.3 ─────────────────────
// Сделай скидку 10% на всё меню (цена * 0.9).
// Ожидаю: { tea: 90, cake: 225 }
{
  const menu = { tea: 100, cake: 250 };

  // ✍️ твой код:
  const result = Object.fromEntries(Object.entries(menu).map(([name, price]) => [name, price * 0.9]))

  console.log('Задача 2:', result);
  // ✅ верно — map возвращает новую пару [name, price * 0.9]
}
