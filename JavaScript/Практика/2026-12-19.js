// ═══ Занятие 2026-12-19 · 4.2 Классы — рассказ 1/3 ═══
// Пиши решение там, где «✍️ твой код». Сохрани (Ctrl+S) и напиши в чат «готово».
// Запустить самому: node "Практика/2026-12-19.js"

// ─── Задача 1 · 🌱 · 4.2 ─────────────────────
// Класс Book: поля title, author, pages.
// Геттер isLong — true, если страниц больше 400.
// Ожидаю:
// Задача 1: Война и мир true
// Задача 1: Колобок false
{
  class Book {
    constructor(title, author, pages) {
      this.title = title;
      this.author = author;
      this.pages = pages
    }

    get isLong() {
      return this.pages > 400
    }
  }


  const b1 = new Book('Война и мир', 'Толстой', 1300);
  const b2 = new Book('Колобок', 'народ', 12);

  console.log('Задача 1:', b1.title, b1.isLong);
  console.log('Задача 1:', b2.title, b2.isLong);
}
// ✅ верно — с первой попытки, геттер с return

// ─── Задача 2 · 🌿 · 4.2 ─────────────────────
// Класс Cart: add(product), remove(title), геттер total.
// Заполни два пропуска /* … */.
// Ожидаю:
// Задача 2: 100
// Задача 2: 60
{
  class Cart {
    constructor() {
      this.items = [];
    }

    add(product) {
      this.items.push(product);
    }

    remove(title) {
      // оставить товары, у которых название НЕ title
        this.items = this.items.filter(
       (item) => item.title != title
       );
      }

    get total() {
      // сумма item.price всех товаров
      return this.items.reduce(
        (sum, item) => (sum + item.price),
        0
      );
    }
  }

  const cart = new Cart();
  cart.add({ title: 'Чай', price: 40 });
  cart.add({ title: 'Кофе', price: 60 });
  console.log('Задача 2:', cart.total);

  cart.remove('Чай');
  console.log('Задача 2:', cart.total);
}
// ✅ верно — с первой попытки; совет: !== вместо != (строгое сравнение)
