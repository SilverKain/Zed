// ═══ Занятие 2026-12-18 · практика: 4.1 Прототипы, 3.3 копии ═══
// Пиши решение там, где «✍️ твой код». Сохрани (Ctrl+S) и напиши в чат «готово».
// Запустить самому: node "Практика/2026-12-18.js"

// ─── Задача 1 · 🌿 · 4.1 ─────────────────────
// Впиши вместо /* … */ имена прототипов,
// чтобы все три проверки дали true.
// Подсказка: смотри на слово после new.
// Ожидаю: true true true
{
  const s = new Set(['a', 'b', 'a']);

  const p1 = Object.getPrototypeOf(s);
  const p2 = Object.getPrototypeOf(p1);
  const p3 = Object.getPrototypeOf(p2);

  // ✍️ твой код:
  console.log('Задача 1:',
    p1 === Set.prototype,
    p2 === Object.prototype,
    p3 === null
  );
  // ✅ верно — Set.prototype → Object.prototype → null
}

// ─── Задача 2 · 🌿 · 3.3 ─────────────────────
// Хотели поменять город только у копии,
// но у оригинала он тоже поменялся.
// Ожидаю: Омск Тула
{
  const user = {
    name: 'Аня',
    address: { city: 'Омск' },
  };
  const copy = { ...user };

  // 🐞 тут что-то не так — исправь
  copy.address = {city: 'Тула'};

  console.log('Задача 2:',
    user.address.city,
    copy.address.city
  );
  // ✅ верно — новый объект в copy.address, склад user не тронут
}
