// ═══ Занятие 2026-12-10 · повторение 3.3 + 3.4 Map и Set — рассказ 2/3 ═══
// Пиши решение там, где «✍️ твой код». Сохрани (Ctrl+S) и напиши в чат «готово».
// Запустить самому: node "Практика/2026-12-10.js"

// ─── Задача 1 · 🌿 · 3.3 ─────────────────────
// Цены в рублях. Сделай НОВЫЙ объект, где каждая цена со скидкой 10% (умножь на 0.9).
// Ключи те же. Исходный prices не меняй.
// Ожидаю: { tea: 90, coffee: 180, cake: 270 }
{
  const prices = { tea: 100, coffee: 200, cake: 300 };

  // ✍️ твой код:
  const sale = Object.fromEntries(Object.entries(prices).map(([name,price]) => [name, price * 0.9]))

  console.log('Задача 1:', sale);
  console.log('prices не тронут:', prices);
}
// ✅ верно — entries → map по паре → fromEntries, с первой попытки

// ─── Задача 2 · 🌿 · 3.4 ─────────────────────
// Убери повторы БЕЗ учёта регистра: 'Olya@mail.ru' и 'olya@mail.ru' — один адрес.
// Результат — массив адресов в нижнем регистре.
// Ожидаю: [ 'olya@mail.ru', 'ira@mail.ru' ]
{
  const emails = ['Olya@mail.ru', 'olya@mail.ru', 'ira@mail.ru'];


  const lowerItems = emails.map((item) => item.toLowerCase());
  const unique = [...new Set(lowerItems)]

  console.log('Задача 2:', unique);
}
// ✅ верно — сначала map → нижний регистр, потом [...new Set()], с первой попытки
