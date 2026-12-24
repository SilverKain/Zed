// ═══ Занятие 2026-12-24 · практика 4.2, 2.1, 1.4 + 4.3 ═══
// Пиши решение там, где «✍️ твой код». Сохрани (Ctrl+S) и напиши в чат «готово».
// Запустить самому: node "Практика/2026-12-24.js"

// ─── Задача 1 · 🌿 · 4.2 ─────────────────────
// Кошелёк: spend тратит деньги, info показывает остаток.
// Сейчас файл падает с ReferenceError. Исправь методы,
// constructor и всё, что ниже класса, не трогай.
// Ожидаю: Оля: 70
//         Макс: 50
{
  class Wallet {
    constructor(owner, money) {
      this.owner = owner;
      this.money = money;
    }

    // 🐞 тут что-то не так — исправь
    spend(sum) {
      this.money = this.money - sum;
    }

    // 🐞 и тут тоже
    info() {
      return `${this.owner}: ${this.money}`;
    }
  }

  const olya = new Wallet('Оля', 100);
  const max = new Wallet('Макс', 50);

  olya.spend(30);

  console.log('Задача 1:', olya.info());
  console.log('Задача 1:', max.info());
}
// ✅ верно с 1-й попытки — this. у полей, а sum остался параметром без this.

// ─── Задача 2 · 🌿 · 2.1 + 1.4 ───────────────
// repeat вызывает переданную функцию дважды и склеивает ответы.
// А) Сейчас TypeError: fn is not a function. Исправь одну строку
//    с пометкой 🐞, саму repeat не трогай.
// Б) Достань из order поля item и gift одной деструктуризацией.
//    Если поля gift в заказе нет, в нём должно быть 'открытка'.
// Ожидаю: динь-динь-
//         чай открытка
{
  const repeat = (fn) => fn() + fn();
  const ring = () => 'динь-';

  // 🐞 тут что-то не так — исправь
  const sound = repeat(ring);

  console.log('Задача 2:', sound);

  const order = { item: 'чай', price: 90 };

  // ✍️ твой код (вместо /* … */):
  const { item, gift = 'открытка' } = order;

  console.log('Задача 2:', item, gift);
}
// ✅ верно с 1-й попытки — ring без (): отдаём саму функцию; дефолт сработал, поля gift нет.

// ─── Задача 3 · 🌱 · 4.3 ─────────────────────
// Термостат: температура спрятана, менять её можно только через set.
// set(t) принимает значения от 10 до 30, остальные молча пропускает.
// Замени три пропуска /* … */ (сейчас файл падает, это нормально).
// Ожидаю: 25
//         25
{
  class Thermostat {
    // ✍️ 1) объяви приватное поле temp, начальное значение 20
    #temp = 20;

    set(t) {
      // ✍️ 2) условие: t не меньше 10 и не больше 30
      if (t >= 10 && t <= 30) {
        // ✍️ 3) запиши t в приватное поле
       this.#temp = t
      }
    }

    show() {
      return this.#temp;
    }
  }

  const home = new Thermostat();

  home.set(25);
  console.log('Задача 3:', home.show());

  home.set(100);
  console.log('Задача 3:', home.show());
}
// ✗ → ✅ с 3-й попытки: t — параметр, без this.; this.t было undefined.
// Границы потом поправил на >= и <=: 10 и 30 тоже подходят.

// ─── Задача 4 · 🌿 · 4.3 ─────────────────────
// Course уже готов. Сделай наследника VideoCourse:
// у него есть title (его запишет родитель) и своё поле hours.
// Замени три пропуска /* … */.
// Ожидаю: Курс: JS
//         JS, 12 ч
{
  class Course {
    constructor(title) {
      this.title = title;
    }

    info() {
      return `Курс: ${this.title}`;
    }
  }

  // ✍️ 1) укажи родителя
  class VideoCourse extends Course {
    constructor(title, hours) {
      // ✍️ 2) пусть родитель запишет title
      super(title)

      // ✍️ 3) запиши своё поле hours
      this.hours = hours
    }

    length() {
      return `${this.title}, ${this.hours} ч`;
    }
  }

  const js = new VideoCourse('JS', 12);

  console.log('Задача 4:', js.info());
  console.log('Задача 4:', js.length());
}
// ✅ верно с 1-й попытки — extends, super(title) первым, потом своё поле hours.
