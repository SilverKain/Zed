// ═══ Занятие 2026-12-22 · 3.2 практика + 4.2 Классы — рассказ 3/3 + 4.3 ═══
// Пиши решение там, где «✍️ твой код». Сохрани (Ctrl+S) и напиши в чат «готово».
// Запустить самому: node "Практика/2026-12-22.js"

// ─── Задача 1 · 🌿 · 3.2 ─────────────────────
// Нужна самая дешёвая книга со скидкой: цена 100.
// Но исходный список books меняться не должен.
// Ожидаю: 100 250
{
  const books = [
    { title: 'Дюна', price: 400 },
    { title: 'Му-му', price: 250 },
  ];

  // 🐞 тут что-то не так — исправь
  const sorted = books.toSorted((a, b) => a.price - b.price);

  const cheap = { ...sorted[0] };
  cheap.price = 100;

  console.log('Задача 1:', cheap.price, books[1].price);
}
// ✗ → ✅ со 2-й попытки: { ...sorted[0] } — новый объект, исходная книга цела.
// Сначала сменил индекс на [1]: вывод совпал, но испортилась «Дюна».

// ─── Задача 2 · 🌿 · 4.2 ─────────────────────
// Игрок написан по-старому. Перепиши его в класс Player:
// 1) constructor — имя и score, который у всех начинается с 0
// 2) метод win() — прибавляет 10 очков
// 3) новый метод info() — возвращает строку вида 'Ира: 10'
// Пока методов нет, файл будет падать с TypeError — это нормально.
// Ожидаю: Ира: 20
//         Лев: 0
//         true
{
  // так было (не трогай, это образец):
  function OldPlayer(name) {
    this.name = name;
    this.score = 0;
  }
  OldPlayer.prototype.win = function () {
    this.score = this.score + 10;
  };

  class Player {
    constructor(name) {
      this.name = name;
      this.score = 0;
    }

    win() {
      return this.score = this.score + 10;
    }

    info() {
      return `${this.name}: ${this.score}`;
    }
     }

  const ira = new Player('Ира');
  const lev = new Player('Лев');


  ira.win();
  ira.win();



  console.log('Задача 2:', ira.info());
  console.log('Задача 2:', lev.info());
  console.log('Задача 2:', ira.win === lev.win);
}
// ✗ → ✅ с 4-й попытки: метод называется по действию (win), а не по
// игроку (lev, ira). В info() очки берём через this.score.
