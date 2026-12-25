module Demo
  class Housing < Workspace
    LOCALE = "ru".freeze
    TIME_ZONE = "Europe/Moscow".freeze
    ACCENT = "#0f766e".freeze
    START = 330
    WIKI = "https://thumb.wikimedia.org/wikipedia/commons/thumb".freeze
    PHOTOS = {
      prosvet: "#{WIKI}/f/f6/Saint_Petersburg_Prospekt_Prosvescheniya_2025-03_1742061597.jpg/" \
        "960px-Saint_Petersburg_Prospekt_Prosvescheniya_2025-03_1742061597.jpg",
      panel: "#{WIKI}/6/6c/Prospekt_Prosvescheniya_2016-03_1459105173.jpg/960px-Prospekt_Prosvescheniya_2016-03_1459105173.jpg",
      grazhdansky: "#{WIKI}/9/91/Main_House_Grazhdanskiy_prospekt.jpg/960px-Main_House_Grazhdanskiy_prospekt.jpg",
      khrushchevka: "#{WIKI}/2/28/Saint_Petersburg_Narodnogo_Opolcheniya_Prospect_55_2025-03_1029.JPG/" \
        "960px-Saint_Petersburg_Narodnogo_Opolcheniya_Prospect_55_2025-03_1029.JPG",
      stalinka: "#{WIKI}/a/a6/Saint-Petersburg._84_Sedova_street.jpg/960px-Saint-Petersburg._84_Sedova_street.jpg",
      brick: "#{WIKI}/7/7a/Saint_Petersburg_Bumazhnaya_Street_22_k2_2025-03_677.JPG/" \
        "960px-Saint_Petersburg_Bumazhnaya_Street_22_k2_2025-03_677.JPG",
      modern: "#{WIKI}/b/bf/6393.1._St._Petersburg._Chistyakovskaya_street%2C_1A.jpg/" \
        "960px-6393.1._St._Petersburg._Chistyakovskaya_street%2C_1A.jpg",
      ozerki: "#{WIKI}/b/b6/6394.1._St._Petersburg._Ozerki_Historic_District.jpg/" \
        "960px-6394.1._St._Petersburg._Ozerki_Historic_District.jpg",
      metro: "#{WIKI}/7/77/0392Aa._Prospekt_Prosveshcheniya_metro_station.jpg/" \
        "960px-0392Aa._Prospekt_Prosveshcheniya_metro_station.jpg"
    }.freeze
    WEATHER = "https://api.open-meteo.com/v1/forecast?latitude=60.05&longitude=30.33&current_weather=true".freeze
    RATES = "https://open.er-api.com/v6/latest/USD".freeze
    LOGO = <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" rx="14" fill="#0f766e"/><path d="M14 31 32 15l18 16v19H14z" fill="#ccfbf1"/><path d="M27 50V37h10v13z" fill="#0f766e"/><path d="M20 30h6v6h-6zm18 0h6v6h-6z" fill="#0f766e"/></svg>
    SVG
      .freeze
    CATEGORIES = [
      "Сантехника",
      "Электрика",
      "Отопление",
      "Лифт",
      "Домофон",
      "Уборка",
      "Кровля",
      "Окна и двери",
      "Прочее"
    ].freeze
    URGENCY = %w[Обычная Срочная Аварийная].freeze
    STATUSES = ["Новая", "Назначена", "В работе", "Выполнена", "Отклонена"].freeze
    POSITIONS = [
      "Директор",
      "Главный инженер",
      "Бухгалтер",
      "Диспетчер",
      "Сантехник",
      "Электрик",
      "Мастер участка",
      "Дворник",
      "Уборщица"
    ].freeze
    PERMITS = [
      "Электробезопасность III группа",
      "Работа на высоте",
      "Газовое оборудование",
      "Лифты",
      "Сварка"
    ].freeze
    METERS = %w[ХВС ГВС Электричество Отопление Газ].freeze
    RESOURCES = ["ХВС", "ГВС", "Электричество день", "Электричество ночь"].freeze
    WAYS = %w[Приложение Сайт Телефон Лично].freeze
    PAY_WAYS = %w[Онлайн Банк Госуслуги Касса].freeze
    OWNERSHIP = %w[Частная Муниципальная Аренда].freeze
    SERIES = %w[Панельный Кирпичный Монолитный Сталинский].freeze
    SERVICES = [
      "Лифты",
      "Вывоз мусора",
      "Домофоны",
      "Уборка",
      "Кровля",
      "Электросети",
      "Дезинсекция",
      "Вентиляция"
    ].freeze
    FORMS = %w[Очная Заочная Очно-заочная].freeze
    MALE = %w[
      Александр
      Дмитрий
      Сергей
      Андрей
      Алексей
      Максим
      Евгений
      Владимир
      Николай
      Иван
      Павел
      Роман
      Олег
      Виктор
      Григорий
    ]
      .freeze
    FEMALE = %w[
      Елена
      Ольга
      Наталья
      Татьяна
      Ирина
      Светлана
      Анна
      Мария
      Екатерина
      Юлия
      Галина
      Людмила
      Вера
      Надежда
      Анастасия
    ]
      .freeze
    FATHERS = %w[
      Александр
      Дмитрий
      Сергей
      Андрей
      Алексей
      Владимир
      Николай
      Иван
      Павел
      Виктор
      Олег
      Пётр
    ]
      .freeze
    SURNAMES = %w[
      Иванов
      Смирнов
      Кузнецов
      Попов
      Васильев
      Петров
      Соколов
      Михайлов
      Новиков
      Фёдоров
      Морозов
      Волков
      Алексеев
      Лебедев
      Семёнов
      Егоров
      Павлов
      Козлов
      Степанов
      Николаев
      Орлов
      Андреев
      Макаров
      Никитин
      Захаров
      Гусев
      Тихонов
      Белов
      Комаров
      Киселёв
    ]
      .freeze
    PROBLEMS = {
      "Сантехника" => [
        "Течёт смеситель на кухне",
        "Капает из-под ванны, жалуются соседи снизу",
        "Засор в кухонном стояке",
        "Слабый напор горячей воды",
        "Шумит бачок унитаза",
        "Нужно заменить кран на стояке ХВС",
        "Течь на резьбе полотенцесушителя"
      ],
      "Электрика" => [
        "Нет света в подъезде на 3-м этаже",
        "Выбивает автомат при включении духовки",
        "Искрит розетка в коридоре",
        "Не горит лампа над входом в подъезд",
        "Мигает свет в лифтовом холле",
        "Нет света в подвале"
      ],
      "Отопление" => [
        "Холодные батареи в детской",
        "Батарея греет наполовину, нужно спустить воздух",
        "Стояк отопления холодный по всему подъезду",
        "Течь на радиаторе в спальне",
        "Шум в трубах отопления по ночам"
      ],
      "Лифт" => [
        "Лифт застревает между 5-м и 6-м этажами",
        "Не закрываются двери лифта",
        "Лифт не вызывается с 1-го этажа",
        "В кабине не работает освещение",
        "Лифт дёргается при старте"
      ],
      "Домофон" => [
        "Не открывается дверь с трубки",
        "Домофон не принимает код",
        "Треск в трубке домофона",
        "Не работает вызов квартиры с панели"
      ],
      "Уборка" => [
        "Не убран снег у подъезда",
        "Грязно на лестнице между 4-м и 5-м этажами",
        "Переполнены баки у второго подъезда",
        "Нужна уборка после ремонта на 7-м этаже",
        "Наледь на ступенях"
      ],
      "Кровля" => [
        "Протечка с крыши в квартире на последнем этаже",
        "Сосульки над входом в подъезд",
        "Течёт козырёк подъезда",
        "Оторвался лист кровельного железа"
      ],
      "Окна и двери" => [
        "Разбито окно на лестничной площадке",
        "Не закрывается дверь на чердак",
        "Продувает окно в подъезде на 2-м этаже",
        "Сломан доводчик входной двери"
      ],
      "Прочее" => [
        "Сломана скамейка у подъезда",
        "Не работает шлагбаум",
        "Нужен пропуск для грузовой машины",
        "Крысы в подвале",
        "Провалилась плитка у входа"
      ]
    }.freeze
    WEIGHTS = [
      ["Сантехника", 28],
      ["Электрика", 18],
      ["Отопление", 6],
      ["Лифт", 8],
      ["Домофон", 8],
      ["Уборка", 10],
      ["Кровля", 4],
      ["Окна и двери", 6],
      ["Прочее", 8]
    ].freeze
    REJECTIONS = [
      "внутриквартирное оборудование, не в зоне ответственности УК",
      "дубликат заявки",
      "заявитель отказался от визита"
    ].freeze
    def build
      company(
        name: "Северный квартал",
        footer: "УК «Северный квартал» · Санкт-Петербург, пр. Просвещения, 87, к. 1 · диспетчерская круглосуточно: +7 812 555-01-00",
        time_zone: TIME_ZONE,
        currency: "RUB",
        accent: ACCENT,
        upload_kinds: "documents",
        upload_limit: 50,
        logo: LOGO
      )
      people
      logged(at(today - START - 10, 9, 0)) { as(@elena) { things } }
      say("Сотрудники, дома, квартиры, жители, подрядчики, собрания")
      staff
      houses
      flats
      residents
      contractors
      meetings
      say("Заявки")
      requests
      say("Показания и платежи")
      readings
      payments
      corrections
      say("Страницы")
      logged(at(today - START - 8, 14, 0)) { as(@igor) { pages } }
      logged(at(today - 1, 17, 30)) { as(@igor) { Overview.build(@requests) } }
    end

    private

    def people
      @elena = person("Елена Соколова", "admin@metable.local", "admin")
      @igor = person("Игорь Панкратов", "manager@metable.local", "manager", by: @elena)
      @olga = person("Ольга Кузнецова", "olga@metable.local", "manager", by: @elena)
      @marina = person("Марина Ефимова", "user@metable.local", "user", by: @igor)
      @sergey = person("Сергей Дорохов", "sergey@metable.local", "user", by: @igor)
      @artem = person("Артём Лебедев", "artem@metable.local", "user", by: @igor)
      @rustam = person("Рустам Алиев", "rustam@metable.local", "user", by: @igor)
      @james = person("Джеймс Уайт", "james@metable.local", "user", by: @olga, locale: "en")
    end

    def things
      @staff = thing("Сотрудник") do |t|
        t.text("ФИО", required: true)
        t.choice("Должность", POSITIONS)
        t.phone("Телефон")
        t.email("Email")
        t.date("Принят")
        salary = t.money("Оклад")
        t.computed("Ставка в час", [salary, "/", 168])
        t.multi_choice("Допуски", PERMITS)
        t.rating("Оценка жильцов")
        t.boolean("Работает")
        t.long_text("Примечания")
      end

      @houses = thing("Дом") do |t|
        t.text("Адрес", required: true)
        t.choice("Тип дома", SERIES)
        t.text("Год постройки")
        t.integer("Этажей")
        t.integer("Подъездов")
        t.integer("Квартир")
        t.decimal("Площадь, м²")
        t.boolean("Лифт")
        t.reference("Ответственный", @staff)
        t.date("Обслуживается с")
        t.money("Тариф, ₽ за м²")
        t.text("Капремонт, год")
        t.secret("Код домофона")
        t.color("Цвет на схеме")
        t.url("На карте")
        t.image("Фото")
        t.files("Документы")
        t.long_text("Примечания")
      end

      @flats = thing("Квартира") do |t|
        t.text("Номер", required: true)
        t.reference("Дом", @houses, required: true)
        t.integer("Подъезд")
        t.integer("Этаж")
        t.integer("Комнат")
        area = t.decimal("Площадь, м²")
        t.computed("Содержание в месяц", [area, "*", 36.4])
        t.text("Лицевой счёт")
        t.money("Долг")
        t.multi_choice("Счётчики", METERS)
        t.choice("Собственность", OWNERSHIP)
        t.long_text("Примечания")
      end

      @residents = thing("Житель") do |t|
        t.text("ФИО", required: true)
        t.reference("Квартира", @flats, required: true)
        t.phone("Телефон")
        t.email("Email")
        t.date("Дата рождения")
        t.boolean("Собственник")
        t.percent("Льгота")
        t.date("Проживает с")
        t.long_text("Примечания")
      end

      @requests = thing("Заявка") do |t|
        t.text("Номер", required: true)
        t.reference("Квартира", @flats, required: true)
        t.reference("Заявитель", @residents)
        t.choice("Категория", CATEGORIES, required: true)
        t.long_text("Описание")
        created = t.datetime("Создана", required: true)
        t.choice("Срочность", URGENCY)
        t.reference("Исполнитель", @staff)
        t.choice("Статус", STATUSES)
        t.date("Плановая дата")
        t.time("Визит с")
        done = t.date("Выполнена")
        t.computed("Дней в работе", [done, "-", created])
        t.rating("Оценка")
        t.boolean("Платная")
        t.money("Стоимость")
        t.files("Вложения")
      end

      @readings = thing("Показание счётчика") do |t|
        t.text("Счётчик", required: true)
        t.reference("Квартира", @flats, required: true)
        t.date("Дата", required: true)
        t.choice("Ресурс", RESOURCES, required: true)
        previous = t.decimal("Предыдущее")
        current = t.decimal("Текущее", required: true)
        t.computed("Расход", [current, "-", previous])
        t.reference("Передал", @residents)
        t.choice("Способ", WAYS)
        t.boolean("Проверено")
      end

      @payments = thing("Платёж") do |t|
        t.text("Назначение", required: true)
        t.reference("Квартира", @flats, required: true)
        t.datetime("Дата", required: true)
        t.money("Сумма", required: true)
        t.date("За месяц")
        t.choice("Способ", PAY_WAYS)
        t.boolean("Проведён")
        t.files("Квитанция")
        t.long_text("Комментарий")
      end

      @contractors = thing("Подрядчик") do |t|
        t.text("Название", required: true)
        t.text("ИНН")
        t.multi_choice("Услуги", SERVICES)
        t.text("Контактное лицо")
        t.phone("Телефон")
        t.email("Email")
        t.url("Сайт")
        t.date("Договор до")
        t.money("Сумма договора")
        t.rating("Оценка")
        t.boolean("Действующий")
        t.color("Цвет")
        t.files("Договор")
        t.long_text("Примечания")
      end

      @meetings = thing("Собрание") do |t|
        t.text("Тема", required: true)
        t.reference("Дом", @houses, required: true)
        t.date("Дата", required: true)
        t.time("Начало")
        t.choice("Форма", FORMS)
        t.long_text("Повестка")
        t.reference("Инициатор", @residents)
        t.integer("Голосов всего")
        yes = t.integer("За")
        no = t.integer("Против")
        t.computed("Проголосовало", [yes, "+", no])
        t.percent("Кворум")
        t.boolean("Состоялось")
        t.files("Протокол")
      end
    end

    def staff
      rows = [
        [
          "Елена Соколова",
          "Директор",
          "01",
          "elena",
          Date.new(2016, 1, 11),
          145_000,
          [],
          5,
          true,
          nil
        ],
        [
          "Игорь Панкратов",
          "Главный инженер",
          "02",
          "igor",
          Date.new(2017, 3, 6),
          110_000,
          [
            "Электробезопасность III группа",
            "Работа на высоте",
            "Газовое оборудование"
          ],
          5,
          true,
          nil
        ],
        [
          "Ольга Кузнецова",
          "Бухгалтер",
          "03",
          "olga",
          Date.new(2018, 9, 3),
          85_000,
          [],
          nil,
          true,
          nil
        ],
        [
          "Марина Ефимова",
          "Диспетчер",
          "04",
          "marina",
          Date.new(2021, 2, 1),
          62_000,
          [],
          5,
          true,
          "Смена с 8:00 до 20:00, по субботам дежурит через неделю."
        ],
        [
          "Сергей Дорохов",
          "Сантехник",
          "05",
          "sergey",
          Date.new(2019, 6, 17),
          78_000,
          ["Сварка", "Газовое оборудование"],
          4,
          true,
          nil
        ],
        [
          "Артём Лебедев",
          "Электрик",
          "06",
          "artem",
          Date.new(2020, 11, 9),
          80_000,
          ["Электробезопасность III группа", "Работа на высоте"],
          5,
          true,
          nil
        ],
        [
          "Рустам Алиев",
          "Мастер участка",
          "07",
          "rustam",
          Date.new(2018, 4, 2),
          72_000,
          ["Работа на высоте", "Лифты"],
          4,
          true,
          "Ведёт дома на Просвещения, Композиторов и Выборгском."
        ],
        [
          "Джеймс Уайт",
          "Диспетчер",
          "08",
          "james",
          today - 60,
          60_000,
          [],
          nil,
          true,
          "Работает с иностранными жильцами Выборгского шоссе, интерфейс на английском."
        ],
        [
          "Наталья Громова",
          "Уборщица",
          "09",
          "natalya",
          Date.new(2022, 8, 15),
          48_000,
          [],
          4,
          true,
          nil
        ],
        [
          "Виктор Плотников",
          "Дворник",
          "10",
          "viktor",
          Date.new(2015, 10, 5),
          52_000,
          [],
          3,
          false,
          "Уволился в июне, дворы передали подрядчику «Чистый двор»."
        ]
      ]
      @staff_rows = {}
      rows.each_with_index do |(name, position, phone, local, hired, salary, permits, rating, active, notes), i|
        @staff_rows[name] = add(
          @staff,
          @elena,
          at(today - START - 9, 10, 4 * i),
          {
            "ФИО" => name,
            "Должность" => position,
            "Телефон" => "+7 812 555-01-#{phone}",
            "Email" => "#{local}@severny-kvartal.example.com",
            "Принят" => [hired, today - START - 9].min,
            "Оклад" => salary,
            "Допуски" => permits,
            "Оценка жильцов" => rating,
            "Работает" => active,
            "Примечания" => notes
          }
        )
      end
    end

    def houses
      rows = [
        [
          "пр. Просвещения, 87, к. 1",
          "30.334,60.051",
          "Панельный",
          1985,
          16,
          4,
          256,
          13_420.5,
          true,
          "Рустам Алиев",
          Date.new(2016, 1, 1),
          34.5,
          2019,
          "4571#",
          "#2563eb",
          :prosvet,
          24,
          "Серия 137. Кровля плоская, заменена в 2019. Домофоны Vizit, обслуживает «Домофон-Сити»."
        ],
        [
          "ул. Композиторов, 12",
          "30.312,60.060",
          "Панельный",
          1978,
          9,
          6,
          216,
          10_850.0,
          true,
          "Рустам Алиев",
          Date.new(2016, 1, 1),
          33.8,
          2016,
          "1234#",
          "#10b981",
          :panel,
          24,
          "Серия 606. Лифты заменены в 2016 по программе капремонта."
        ],
        [
          "ул. Есенина, 26",
          "30.331,60.045",
          "Панельный",
          1968,
          5,
          4,
          80,
          3_610.0,
          false,
          "Игорь Панкратов",
          Date.new(2018, 7, 1),
          29.9,
          nil,
          "0808#",
          "#f59e0b",
          :khrushchevka,
          16,
          "Хрущёвка серии 1-507. Газ, без лифта. Стояки ХВС заменены в 2022."
        ],
        [
          "пр. Луначарского, 60",
          "30.363,60.038",
          "Кирпичный",
          1990,
          12,
          2,
          96,
          5_900.0,
          true,
          "Рустам Алиев",
          Date.new(2019, 3, 1),
          36.2,
          nil,
          "2211#",
          "#7c3aed",
          :grazhdansky,
          20,
          "Кирпично-монолитный, два подъезда, кладовые в подвале. Кровля скатная, осмотр каждую весну."
        ],
        [
          "ул. Сикейроса, 15",
          "30.318,60.033",
          "Сталинский",
          1955,
          5,
          3,
          45,
          3_100.0,
          false,
          "Игорь Панкратов",
          Date.new(2020, 1, 1),
          38.0,
          2014,
          "1955#",
          "#b91c1c",
          :stalinka,
          12,
          "Высокие потолки, деревянные перекрытия в части квартир. Фасад отреставрирован в 2014."
        ],
        [
          "Выборгское ш., 5, к. 3",
          "30.317,60.024",
          "Монолитный",
          2018,
          24,
          3,
          420,
          22_500.0,
          true,
          "Рустам Алиев",
          Date.new(2021, 9, 1),
          42.7,
          nil,
          "7777#",
          "#0ea5e9",
          :modern,
          28,
          "Новостройка: три лифта на подъезд, паркинг, консьерж. Гарантия застройщика закончилась в 2023."
        ]
      ]
      @house_rows = {}
      @house_info = {}
      rows
        .each_with_index do |
            (address, point, series, year, floors, entrances, flats, area, lift, manager, since, tariff, repair, code, color, photo, sample, notes),
            i
          |
          row = add(
            @houses,
            @igor,
            at(today - START - 7, 9, 10 * i),
            {
              "Адрес" => address,
              "Тип дома" => series,
              "Год постройки" => year.to_s,
              "Этажей" => floors,
              "Подъездов" => entrances,
              "Квартир" => flats,
              "Площадь, м²" => area,
              "Лифт" => lift,
              "Ответственный" => @staff_rows[manager].key,
              "Обслуживается с" => since,
              "Тариф, ₽ за м²" => tariff,
              "Капремонт, год" => repair&.to_s,
              "Код домофона" => code,
              "Цвет на схеме" => color,
              "На карте" => "https://yandex.ru/maps/?ll=#{point}&z=17&pt=#{point}",
              "Фото" => PHOTOS[photo],
              "Документы" => [passport_pdf(address, series, year, floors, flats, area)],
              "Примечания" => notes
            }
          )
          @house_rows[address] = row
          @house_info[row.key] = {
            address: address,
            short: address.split(",").first,
            floors: floors,
            entrances: entrances,
            flats: flats,
            tariff: tariff,
            sample: sample,
            gas: series != "Монолитный" && year < 1970,
            heating: series == "Монолитный"
          }
        end
    end

    def passport_pdf(address, series, year, floors, flats, area)
      pdf(
        @houses,
        "tekhpasport-#{Identifier.from(address, fallback: "dom")}.pdf",
        "Технический паспорт многоквартирного дома",
        [
          "Адрес: Санкт-Петербург, #{address}",
          "Тип: #{series.downcase}, год постройки #{year}",
          "Этажность: #{floors}, квартир: #{flats}",
          "Общая площадь помещений: #{area} м²",
          "Фундамент: сборный железобетонный. Кровля: #{floors > 9 ? "плоская рулонная" : "скатная, металл"}",
          "Инженерные сети: ХВС, ГВС, канализация, отопление централизованное",
          "",
          "Выписка для управляющей организации, обновлена при передаче дома."
        ]
      )
    end

    def flats
      @flat_keys = []
      @flat_info = {}
      @house_info.each_with_index do |(house_key, info), h|
        per_entrance = (info[:flats] / info[:entrances].to_f).ceil
        meters = %w[ХВС ГВС Электричество]
        meters << "Отопление" if info[:heating]
        meters << "Газ" if info[:gas]
        n(info[:sample]).times do |i|
          number = (i * (info[:flats] / n(info[:sample]))) + 1 + @random.rand(3)
          rooms = weighted([[1, 35], [2, 40], [3, 22], [4, 3]])
          area = {
            1 => between(310, 380),
            2 => between(440, 560),
            3 => between(600, 780),
            4 => between(820, 980)
          }[rooms] /
            10.0
          debt = weighted([[0, 70], [money(1000, 8000, 10), 20], [money(10_000, 45_000, 10), 10]])
          row = add(
            @flats,
            @olga,
            at(today - START - 6 + h, 10, i % 60),
            {
              "Номер" => number.to_s,
              "Дом" => house_key,
              "Подъезд" => ((number - 1) / per_entrance) + 1,
              "Этаж" => (((number - 1) % per_entrance) / 4) + 1,
              "Комнат" => rooms,
              "Площадь, м²" => area,
              "Лицевой счёт" => format("7801-%d%04d", h + 1, number),
              "Долг" => debt,
              "Счётчики" => meters,
              "Собственность" => weighted(
                [["Частная", 80], ["Муниципальная", 12], ["Аренда", 8]]
              ),
              "Примечания" => (
                if chance(0.08)
                  pick(
                    [
                      "Сдаётся, связь через собственника",
                      "Ремонт до конца октября",
                      "Ключи от щитка у консьержа"
                    ]
                  )
                end
              )
            }
          )
          @flat_keys << row.key
          @flat_info[row.key] = {number: number, house: info[:short], area: area, tariff: info[:tariff], meters: meters}
        end
      end
    end

    def residents
      @flat_residents = Hash.new { |hash, key| hash[key] = [] }
      @flat_keys.each_with_index do |flat_key, i|
        next if chance(0.15)

        count = chance(0.25) ? 2 : 1
        count.times do |j|
          moved = today - START - 5 + (i % 40)
          row = add(
            @residents,
            (i.even? ? @marina : @olga),
            at(moved, 11, ((i * 3) + j) % 60),
            {
              "ФИО" => full_name,
              "Квартира" => flat_key,
              "Телефон" => (
                if chance(0.9)
                  format(
                    "+7 921 %03d-%02d-%02d",
                    between(100, 999),
                    between(10, 99),
                    between(10, 99)
                  )
                end
              ),
              "Email" => (
                "#{Identifier.from(@last_name, fallback: "resident")}#{between(70, 99)}@example.com" if chance(0.5)
              ),
              "Дата рождения" => Date.new(between(1945, 2002), between(1, 12), between(1, 28)),
              "Собственник" => j.zero? && chance(0.85),
              "Льгота" => weighted([[nil, 85], [30, 10], [50, 5]]),
              "Проживает с" => Date.new(between(2004, 2025), between(1, 12), between(1, 28)),
              "Примечания" => (
                if chance(0.06)
                  pick(
                    [
                      "Ключи от подвала",
                      "Просит звонить после 18:00",
                      "Старший по подъезду"
                    ]
                  )
                end
              )
            }
          )
          @flat_residents[flat_key] << row.key
        end
      end
    end

    def full_name
      female = chance(0.55)
      first = pick(female ? FEMALE : MALE)
      father = pick(FATHERS)
      patronymic = if father.end_with?("й")
        father.chop + (female ? "евна" : "евич")
      else
        father +
          (female ? "овна" : "ович")
      end

      @last_name = pick(SURNAMES)
      "#{@last_name}#{"а" if female} #{first} #{patronymic}"
    end

    def contractors
      rows = [
        [
          "Лифт-Сервис Северо-Запад",
          "7802451190",
          ["Лифты"],
          "Антон Гринёв",
          "02",
          Date.new(2027, 3, 31),
          1_860_000,
          4,
          true,
          "#2563eb",
          "Аварийная бригада круглосуточно, выезд до 40 минут."
        ],
        [
          "ЭкоТранс",
          "7810334512",
          ["Вывоз мусора"],
          "Диспетчер",
          "03",
          today + 210,
          940_000,
          3,
          true,
          "#65a30d",
          "Вывоз по понедельникам, средам и пятницам. Крупногабарит по заявке."
        ],
        [
          "Домофон-Сити",
          "7804119873",
          ["Домофоны"],
          "Олег Санин",
          "04",
          today + 100,
          264_000,
          5,
          true,
          "#7c3aed",
          nil
        ],
        [
          "Чистый двор",
          "7813008251",
          ["Уборка"],
          "Ирина Валеева",
          "05",
          today + 45,
          1_150_000,
          4,
          true,
          "#0ea5e9",
          "С июня ведут дворы всех шести домов."
        ],
        [
          "КровляПро",
          "7805672204",
          ["Кровля"],
          "Сергей Мартынов",
          "06",
          today - 30,
          380_000,
          3,
          false,
          "#f59e0b",
          "Договор закончился, новый на согласовании."
        ],
        [
          "ПетроЭлектроМонтаж",
          "7811556789",
          ["Электросети"],
          "Дмитрий Ковалёв",
          "07",
          Date.new(2027, 12, 31),
          720_000,
          4,
          true,
          "#dc2626",
          nil
        ],
        [
          "ДезСтандарт",
          "7806224410",
          ["Дезинсекция"],
          "Анна Ласточкина",
          "08",
          today + 300,
          96_000,
          5,
          true,
          "#16a34a",
          "Плановая обработка подвалов раз в квартал."
        ],
        [
          "Вента-Климат",
          "7803990017",
          %w[Вентиляция Кровля],
          "Павел Жуков",
          "09",
          today + 150,
          410_000,
          4,
          true,
          "#0f766e",
          "Чистка вентшахт в монолитном доме на Выборгском."
        ]
      ]
      @contractor_rows = {}
      rows
        .each_with_index do |(name, inn, services, contact, phone, until_date, amount, rating, active, color, notes), i|
          @contractor_rows[name] = add(
            @contractors,
            @igor,
            at(today - START - 4, 15, 5 * i),
            {
              "Название" => name,
              "ИНН" => inn,
              "Услуги" => services,
              "Контактное лицо" => contact,
              "Телефон" => "+7 812 555-02-#{phone}",
              "Email" => "office@#{Identifier.from(name, fallback: "firm").tr("_", "-")}.example.com",
              "Сайт" => "https://#{Identifier.from(name, fallback: "firm").tr("_", "-")}.example.com",
              "Договор до" => until_date,
              "Сумма договора" => amount,
              "Оценка" => rating,
              "Действующий" => active,
              "Цвет" => color,
              "Договор" => [contract_pdf(name, services, until_date, amount)],
              "Примечания" => notes
            }
          )
        end
    end

    def contract_pdf(name, services, until_date, amount)
      pdf(
        @contractors,
        "dogovor-#{Identifier.from(name, fallback: "firm").tr("_", "-")}.pdf",
        "Договор на обслуживание",
        [
          "Заказчик: ООО «УК Северный квартал»",
          "Исполнитель: #{name}",
          "Предмет: #{services.join(", ").downcase} в многоквартирных домах заказчика",
          "Срок действия: до #{I18n.l(until_date, format: :long)}",
          "Стоимость: #{FieldType.display("money", BigDecimal(amount.to_s), currency: "RUB")} в год",
          "",
          "Работы принимаются по актам, оплата в течение 10 рабочих дней после подписания акта.",
          "Аварийные заявки принимаются круглосуточно по телефону диспетчерской."
        ]
      )
    end

    def meetings
      rows = [
        [
          "Выбор совета дома",
          "пр. Просвещения, 87, к. 1",
          today - 200,
          "19:00",
          "Очно-заочная",
          "1. Избрание совета дома и председателя.\n2. Отчёт УК за прошлый год.\n3. Разное.",
          256,
          171,
          22,
          75.4,
          true
        ],
        [
          "Капремонт кровли",
          "пр. Луначарского, 60",
          today - 140,
          "18:30",
          "Очная",
          "1. Замена кровельного покрытия за счёт спецсчёта.\n2. Выбор подрядчика.\n3. Сроки работ.",
          96,
          70,
          9,
          82.3,
          true
        ],
        [
          "Установка шлагбаума",
          "ул. Композиторов, 12",
          today - 95,
          "19:00",
          "Заочная",
          "1. Установка шлагбаума на въезде во двор.\n2. Порядок выдачи пультов.\n3. Стоимость и источник финансирования.",
          216,
          118,
          61,
          82.9,
          true
        ],
        [
          "Замена домофонов",
          "ул. Есенина, 26",
          today - 60,
          "18:00",
          "Очно-заочная",
          "1. Замена домофонов на панели с видеокамерой.\n2. Договор с «Домофон-Сити».\n3. Ежемесячная плата.",
          80,
          52,
          6,
          72.5,
          true
        ],
        [
          "Благоустройство двора",
          "Выборгское ш., 5, к. 3",
          today - 30,
          "19:30",
          "Очно-заочная",
          "1. Детская площадка и велопарковка.\n2. Дополнительные камеры.\n3. Утверждение сметы.",
          420,
          231,
          48,
          66.4,
          true
        ],
        [
          "Тариф на следующий год",
          "ул. Сикейроса, 15",
          today - 10,
          "18:00",
          "Очная",
          "1. Индексация тарифа на содержание.\n2. Перечень работ на год.\n3. Разное.",
          45,
          21,
          12,
          73.3,
          true
        ],
        [
          "Перенос контейнерной площадки",
          "ул. Композиторов, 12",
          today - 250,
          "19:00",
          "Заочная",
          "1. Перенос контейнерной площадки от 3-го подъезда.\n2. Согласование с Роспотребнадзором.",
          216,
          97,
          88,
          85.6,
          true
        ],
        [
          "Ремонт подъездов",
          "пр. Луначарского, 60",
          today - 300,
          "18:30",
          "Очная",
          "1. Косметический ремонт двух подъездов.\n2. Выбор цветовой схемы.\n3. График работ.",
          96,
          55,
          4,
          61.5,
          true
        ],
        [
          "Годовой отчёт УК",
          "пр. Просвещения, 87, к. 1",
          today + 12,
          "19:00",
          "Очно-заочная",
          "1. Отчёт о доходах и расходах за год.\n2. План работ на следующий год.\n3. Вопросы жильцов.",
          nil,
          nil,
          nil,
          nil,
          false
        ],
        [
          "Видеонаблюдение",
          "Выборгское ш., 5, к. 3",
          today + 20,
          "19:30",
          "Заочная",
          "1. Установка камер в лифтовых холлах.\n2. Доступ к записям.\n3. Стоимость обслуживания.",
          nil,
          nil,
          nil,
          nil,
          false
        ]
      ]
      rows.each_with_index do |(topic, house, date, start, form, agenda, total, yes, no, quorum, held), i|
        house_key = @house_rows[house].key
        initiator = @flat_keys
          .select { |key| @flat_info[key][:house] == house.split(",").first }
          .flat_map { |key| @flat_residents[key] }
          .first
        add(
          @meetings,
          @marina,
          at([date - 14, today - START].max, 12, i),
          {
            "Тема" => topic,
            "Дом" => house_key,
            "Дата" => date,
            "Начало" => start,
            "Форма" => form,
            "Повестка" => agenda,
            "Инициатор" => initiator,
            "Голосов всего" => total,
            "За" => yes,
            "Против" => no,
            "Кворум" => quorum,
            "Состоялось" => held,
            "Протокол" => (held ? [protocol_pdf(topic, house, date, total, yes, no, quorum)] : nil)
          }
        )
      end
    end

    def protocol_pdf(topic, house, date, total, yes, no, quorum)
      pdf(
        @meetings,
        "protokol-#{date.iso8601}.pdf",
        "Протокол общего собрания собственников",
        [
          "Дом: Санкт-Петербург, #{house}",
          "Дата проведения: #{I18n.l(date, format: :long)}",
          "Тема: #{topic}",
          "Всего голосов: #{total}, приняли участие: #{yes + no}, кворум #{quorum} %",
          "За: #{yes}, против: #{no}",
          "",
          "Решение принято#{" не было" unless yes > no}. Протокол передан в ГИС ЖКХ в течение пяти рабочих дней.",
          "Секретарь собрания: Ефимова М. А."
        ]
      )
    end

    def requests
      @request_counter = 0
      ((today - START)..today).each do |day|
        expected = (0.75 + (winter?(day) ? 0.45 : 0)) * scale
        count = expected.floor + (chance(expected - expected.floor) ? 1 : 0)
        count.times do |i|
          @request_counter += 1
          request(day, i)
        end
      end
    end

    def winter?(day) = [11, 12, 1, 2].include?(day.month)

    def request(day, index)
      flat_key = pick(@flat_keys)
      flat = @flat_info[flat_key]
      resident = @flat_residents[flat_key].first
      category = weighted(
        WEIGHTS.map { |name, weight| [name, name == "Отопление" && winter?(day) ? 30 : weight] }
      )
      urgency = weighted([["Обычная", 70], ["Срочная", 22], ["Аварийная", 8]])
      now = Time.current
      created = [clock(day, 8, 20) + index.minutes, now - 5.minutes].min
      dispatcher = weighted(
        [[@marina, 70], [@james, (day >= today - 60 ? 12 : 0)], [@igor, 10], [@sergey, 4], [@artem, 4]]
      )
      planned = day + {"Аварийная" => 0, "Срочная" => 1, "Обычная" => between(2, 4)}[urgency]
      worker = worker_for(category)
      number = format("З-%s-%04d", day.strftime("%y"), @request_counter)
      paid = chance(0.3) && %w[Лифт Уборка Кровля].exclude?(category)
      photo = if chance(0.25)
        attach(
          @requests,
          "#{number}-foto.jpg",
          "image/jpeg",
          Assets.photo(640, 480, "#94a3b8", "#334155", "#{number} · #{category.downcase}")
        )
      end

      row = add(
        @requests,
        dispatcher,
        created,
        {
          "Номер" => number,
          "Квартира" => flat_key,
          "Заявитель" => resident,
          "Категория" => category,
          "Описание" => "#{pick(PROBLEMS[category])}. #{flat[:house]}, кв. #{flat[:number]}.",
          "Создана" => created,
          "Срочность" => urgency,
          "Статус" => "Новая",
          "Плановая дата" => planned,
          "Визит с" => pick(["09:00", "10:00", "11:00", "14:00", "15:00", "16:00"]),
          "Платная" => paid,
          "Вложения" => (photo ? [photo] : nil)
        }
      )
      if chance(0.05)
        rejected = created + 2.hours
        if rejected <= now
          change(
            @requests,
            row.key,
            @igor,
            rejected,
            {
              "Статус" => "Отклонена",
              "Описание" => "#{row["opisanie"]}\nОтклонена: #{pick(REJECTIONS)}."
            }
          )
        end

        return
      end

      assigned = if created.hour >= 17 || created.saturday? || created.sunday?
        at(
          created.to_date + 1,
          9,
          between(5, 55)
        )
      else
        created +
          between(10, 90).minutes
      end

      return if assigned > now

      change(
        @requests,
        row.key,
        @igor,
        assigned,
        {"Статус" => "Назначена", "Исполнитель" => @staff_rows[worker.last].key}
      )
      started = [at(planned, between(9, 16), between(0, 59)), assigned + 20.minutes].max
      return if started > now

      change(@requests, row.key, worker.first, started, {"Статус" => "В работе"})
      done = started + between(1, 5).hours
      return if done > now

      attrs = {"Статус" => "Выполнена", "Выполнена" => done.to_date}
      if paid
        attrs["Стоимость"] = money(500, 6500, 50)
        if done >= now - 60.days
          act = pdf(
            @requests,
            "#{number}-akt.pdf",
            "Акт выполненных работ № #{number}",
            [
              "Адрес: #{flat[:house]}, кв. #{flat[:number]}",
              "Работы: #{category.downcase}, по заявке от #{I18n.l(created.to_date, format: :long)}",
              "Исполнитель: #{worker.last}",
              "Стоимость: #{FieldType.display("money", BigDecimal(attrs["Стоимость"].to_s), currency: "RUB")}",
              "",
              "Работы выполнены в полном объёме, претензий у заказчика нет."
            ]
          )
          attrs["Вложения"] = [photo, act].compact
        end
      end

      change(@requests, row.key, worker.first, done, attrs)
      rated = at(done.to_date + 1, 11, between(0, 59))
      return if rated > now || chance(0.35)

      score = weighted([[5, 55], [4, 30], [3, 10], [2, 4], [1, 1]])
      change(@requests, row.key, @marina, rated, {"Оценка" => score})
    end

    def worker_for(category)
      case category
      when "Сантехника", "Отопление"
        [@sergey, "Сергей Дорохов"]
      when "Электрика", "Домофон"
        [@artem, "Артём Лебедев"]
      else
        [@rustam, "Рустам Алиев"]
      end
    end

    def readings
      months = (0..11).map { |i| (today << i).beginning_of_month }.reverse
      @flat_keys.sample(n(20), random: @random).each_with_index do |flat_key, i|
        flat = @flat_info[flat_key]
        resources = ["ХВС", "Электричество день"]
        resources << "ГВС" if chance(0.4)
        levels = {
          "ХВС" => between(100, 900).to_f,
          "ГВС" => between(50, 500).to_f,
          "Электричество день" => between(5000, 40_000).to_f
        }
        months.each do |month|
          day = month + between(0, 24)
          next if day > today || day < today - START

          resources.each_with_index do |resource, j|
            previous = levels[resource]
            usage = {
              "ХВС" => between(30, 90) / 10.0,
              "ГВС" => between(20, 60) / 10.0,
              "Электричество день" => between(90, 260).to_f
            }[resource]
            levels[resource] = (previous + usage).round(1)
            way = weighted([["Приложение", 55], ["Сайт", 15], ["Телефон", 20], ["Лично", 10]])
            add(
              @readings,
              (
                if %w[Телефон Лично].include?(way)
                  day >= today - 60 && i.odd? ? @james : @marina
                else
                  @marina
                end
              ),
              at(day, 9 + j, (i * 7) % 60),
              {
                "Счётчик" => "#{resource} · #{flat[:house]}, кв. #{flat[:number]}",
                "Квартира" => flat_key,
                "Дата" => day,
                "Ресурс" => resource,
                "Предыдущее" => previous,
                "Текущее" => levels[resource],
                "Передал" => @flat_residents[flat_key].first,
                "Способ" => way,
                "Проверено" => month < today.beginning_of_month
              }
            )
          end
        end
      end
    end

    def payments
      months = (0..11).map { |i| (today << i).beginning_of_month }.reverse
      @flat_keys.sample(n(40), random: @random).each_with_index do |flat_key, i|
        flat = @flat_info[flat_key]
        months.each do |month|
          day = month + between(0, 27)
          next if day > today || day < today - START

          due = (flat[:area] * flat[:tariff]).round(2)
          partial = chance(0.1)
          amount = partial ? (due / 2).round(2) : due
          time = clock(day, 9, 19) + i.seconds
          add(
            @payments,
            (chance(0.85) ? @olga : @marina),
            time,
            {
              "Назначение" => "Содержание и ремонт за #{I18n.l(month << 1, format: :month)}, кв. #{flat[:number]}, #{flat[:house]}",
              "Квартира" => flat_key,
              "Дата" => time,
              "Сумма" => amount,
              "За месяц" => month << 1,
              "Способ" => weighted(
                [["Онлайн", 45], ["Банк", 25], ["Госуслуги", 20], ["Касса", 10]]
              ),
              "Проведён" => day < today - 2,
              "Квитанция" => (day >= today - 60 ? [receipt_pdf(flat, month << 1, amount, time)] : nil),
              "Комментарий" => (partial ? "Частичная оплата, остаток в следующем месяце" : nil)
            }
          )
        end
      end
    end

    def receipt_pdf(flat, month, amount, time)
      pdf(
        @payments,
        "kvitantsiya-#{month.strftime("%Y-%m")}-#{flat[:number]}.pdf",
        "Квитанция об оплате",
        [
          "Плательщик: лицевой счёт квартиры #{flat[:number]}, #{flat[:house]}",
          "Получатель: ООО «УК Северный квартал», ИНН 7802113355",
          "Назначение: содержание и ремонт общего имущества за #{I18n.l(month, format: :month)}",
          "Сумма: #{FieldType.display("money", BigDecimal(amount.to_s), currency: "RUB")}",
          "Дата операции: #{I18n.l(time, format: :long)}",
          "",
          "Квитанция сформирована автоматически и действительна без подписи."
        ]
      )
    end

    def corrections
      first = @flat_keys.first
      dup = add(
        @requests,
        @james,
        at(today - 6, 12, 15),
        {
          "Номер" => format("З-%s-%04d", today.strftime("%y"), @request_counter),
          "Квартира" => first,
          "Заявитель" => @flat_residents[first].first,
          "Категория" => "Домофон",
          "Описание" => "Не открывается дверь с трубки. Внесена повторно.",
          "Создана" => at(today - 6, 12, 10),
          "Срочность" => "Срочная",
          "Статус" => "Новая",
          "Платная" => false
        }
      )
      remove(@requests, dup.key, @igor, at(today - 6, 15, 30))
      newcomer = add(
        @residents,
        @marina,
        at(today - 1, 10, 20),
        {
          "ФИО" => "Ким Владислав Сергеевич",
          "Квартира" => @flat_keys.last,
          "Телефон" => "+7 921 300-40-50",
          "Собственник" => false,
          "Проживает с" => today - 1
        }
      )
      remove(@residents, newcomer.key, @marina, at(today - 1, 10, 32))
      restore(@residents, newcomer.key, @elena, at(today - 1, 11, 4))
      change(@flats, @flat_keys[3], @olga, at(today - 2, 14, 5), {"Долг" => 0})
      change(
        @contractors,
        @contractor_rows["Чистый двор"].key,
        @igor,
        at(today - 3, 9, 50),
        {
          "Оценка" => 5,
          "Примечания" => "С июня ведут дворы всех шести домов. Замечаний за лето не было."
        }
      )
      return unless @flat_residents[@flat_keys[1]].any?

      change(
        @residents,
        @flat_residents[@flat_keys[1]].first,
        @marina,
        at(today, 9, 12),
        {"Телефон" => "+7 921 555-12-34"}
      )
    end

    def pages
      page("Диспетчерская", slug: "dispatch", period: "week") do |p|
        p.text(
          w: 8,
          h: 4,
          title: "Северный квартал",
          body: "Заявки жильцов, дома и квартиры, показания и платежи в одном месте. Кнопки периода наверху управляют всеми числами и графиками на странице. Руководству доступна отдельная сводка."
        )
        p.stat(
          @requests,
          w: 4,
          title: "Новые заявки",
          filters: [%w[Статус eq Новая]],
          date: :none
        )
        p.stat(
          @requests,
          w: 4,
          title: "Аварийные в работе",
          filters: [
            %w[Срочность eq Аварийная],
            %w[Статус ne Выполнена],
            %w[Статус ne Отклонена]
          ],
          date: :none
        )
        p.stat(@requests, w: 4, title: "Заявок за период", date: "Создана", compare: true)
        p.live(
          w: 4,
          title: "Петербург сейчас, °C",
          url: WEATHER,
          path: "current_weather.temperature",
          refresh: 600
        )
        p.row
        p.table(
          @requests,
          w: 16,
          h: 12,
          title: "Открытые заявки",
          columns: [
            "Номер",
            "Квартира",
            "Категория",
            "Описание",
            "Срочность",
            "Исполнитель",
            "Статус",
            "Плановая дата",
            "Визит с"
          ],
          filters: [%w[Статус ne Выполнена], %w[Статус ne Отклонена]],
          sort: "Плановая дата",
          dir: "asc",
          per: 8,
          create: false,
          edit: true,
          delete: false,
          search: true,
          date: :none
        )
        p.form(
          @requests,
          w: 8,
          h: 12,
          title: "Новая заявка",
          columns: [
            "Номер",
            "Квартира",
            "Заявитель",
            "Категория",
            "Описание",
            "Создана",
            "Срочность",
            "Плановая дата",
            "Визит с",
            "Платная",
            "Вложения"
          ],
          submit: "Принять заявку",
          success: "Заявка принята. Главный инженер назначит исполнителя."
        )
        p.row
        p.latest(w: 8, h: 10, title: "Последние события", limit: 12)
        p.chart(
          @requests,
          w: 8,
          h: 10,
          title: "По категориям",
          chart: "pie",
          group: "Категория",
          date: "Создана"
        )
        p.stat(
          @requests,
          w: 8,
          h: 5,
          title: "Выполнено за период",
          filters: [%w[Статус eq Выполнена]],
          date: "Выполнена",
          compare: true
        )
        p.stat(
          @readings,
          w: 8,
          h: 5,
          x: 16,
          y: 21,
          title: "Показаний за период",
          date: "Дата",
          compare: true
        )
        p.row
        p.link(w: 6, h: 3, title: "Регламент сроков", page: "reglament")
        p.link(w: 6, h: 3, title: "Передать показания", page: "meters")
        p.link(w: 6, h: 3, title: "ГИС ЖКХ", href: "https://dom.gosuslugi.ru/")
        p.live(w: 6, h: 3, title: "Курс доллара, ₽", url: RATES, path: "rates.RUB", refresh: 3600)
      end

      page("Заявки", slug: "requests", period: "month") do |p|
        p.stat(@requests, w: 6, title: "Заявок", date: "Создана", compare: true)
        p.stat(
          @requests,
          w: 6,
          title: "Выполнено",
          filters: [%w[Статус eq Выполнена]],
          date: "Выполнена",
          compare: true
        )
        p.stat(
          @requests,
          w: 6,
          title: "Средняя оценка",
          aggregate: "avg",
          field: "Оценка",
          date: "Выполнена",
          compare: true
        )
        p.stat(
          @requests,
          w: 6,
          title: "Платные работы",
          aggregate: "sum",
          field: "Стоимость",
          filters: [%w[Платная eq true]],
          date: "Выполнена",
          compare: true
        )
        p.row
        p.chart(
          @requests,
          w: 12,
          h: 10,
          title: "Срочность и статус",
          chart: "bar",
          group: "Срочность",
          series: "Статус",
          date: "Создана"
        )
        p.chart(
          @requests,
          w: 12,
          h: 10,
          title: "Заявок по дням",
          chart: "line",
          group: "Создана",
          bucket: "day",
          limit: 31,
          date: "Создана"
        )
        p.row
        p.table(
          @requests,
          w: 24,
          h: 13,
          title: "Все заявки",
          columns: [
            "Номер",
            "Квартира",
            "Заявитель",
            "Категория",
            "Описание",
            "Создана",
            "Срочность",
            "Исполнитель",
            "Статус",
            "Выполнена",
            "Дней в работе",
            "Оценка",
            "Стоимость",
            "Вложения"
          ],
          per: 12,
          create: true,
          edit: true,
          delete: true,
          search: true,
          date: "Создана"
        )
        p.row
        p.pivot(
          @requests,
          w: 12,
          h: 10,
          title: "Исполнители и статусы",
          rows: "Исполнитель",
          cols: "Статус",
          date: "Создана"
        )
        p.table(
          @requests,
          w: 12,
          h: 10,
          title: "Мои заявки",
          mine: true,
          columns: ["Номер", "Категория", "Статус", "Плановая дата"],
          per: 6,
          create: false,
          edit: true,
          delete: false,
          search: false,
          date: "Создана"
        )
      end

      page("Дома и квартиры", slug: "houses") do |p|
        p.stat(@houses, w: 6, title: "Домов")
        p.stat(@flats, w: 6, title: "Квартир в учёте")
        p.stat(@flats, w: 6, title: "Общий долг", aggregate: "sum", field: "Долг")
        p.stat(@flats, w: 6, title: "Должников", filters: [%w[Долг gt 0]])
        p.row
        p.table(
          @houses,
          w: 16,
          h: 11,
          title: "Дома",
          columns: [
            "Адрес",
            "Тип дома",
            "Год постройки",
            "Этажей",
            "Квартир",
            "Лифт",
            "Ответственный",
            "Тариф, ₽ за м²",
            "На карте",
            "Фото",
            "Документы"
          ],
          per: 6,
          create: true,
          edit: true,
          delete: false,
          search: false
        )
        p.image(w: 8, h: 11, title: "пр. Просвещения, 87, к. 1", url: PHOTOS[:prosvet], fit: "cover")
        p.row
        p.table(
          @flats,
          w: 24,
          h: 12,
          title: "Квартиры",
          columns: [
            "Номер",
            "Дом",
            "Подъезд",
            "Этаж",
            "Комнат",
            "Площадь, м²",
            "Содержание в месяц",
            "Лицевой счёт",
            "Долг",
            "Счётчики",
            "Собственность"
          ],
          per: 10,
          create: true,
          edit: true,
          delete: false,
          search: true
        )
        p.row
        p.chart(
          @flats,
          w: 12,
          h: 10,
          title: "Долг по домам",
          chart: "bar",
          group: "Дом",
          aggregate: "sum",
          field: "Долг"
        )
        p.pivot(
          @flats,
          w: 12,
          h: 10,
          title: "Квартиры по домам и форме собственности",
          rows: "Дом",
          cols: "Собственность"
        )
      end

      page("Жители", slug: "residents") do |p|
        p.stat(@residents, w: 6, title: "Жителей")
        p.stat(
          @residents,
          w: 6,
          title: "Собственников",
          filters: [%w[Собственник eq true]]
        )
        p.stat(@residents, w: 6, title: "Со льготой", filters: [%w[Льгота gt 0]])
        p.stat(@residents, w: 6, title: "Без телефона", filters: [["Телефон", "empty", ""]])
        p.row
        p.table(
          @residents,
          w: 16,
          h: 13,
          title: "Жители",
          columns: [
            "ФИО",
            "Квартира",
            "Телефон",
            "Email",
            "Собственник",
            "Льгота",
            "Проживает с"
          ],
          per: 10,
          create: true,
          edit: true,
          delete: false,
          search: true
        )
        p.form(
          @residents,
          w: 8,
          h: 13,
          title: "Новый житель",
          columns: [
            "ФИО",
            "Квартира",
            "Телефон",
            "Email",
            "Дата рождения",
            "Собственник",
            "Льгота",
            "Проживает с",
            "Примечания"
          ],
          submit: "Добавить",
          success: "Житель добавлен"
        )
        p.row
        p.chart(
          @residents,
          w: 12,
          h: 9,
          title: "Собственники и наниматели",
          chart: "pie",
          group: "Собственник"
        )
        p.chart(
          @residents,
          w: 12,
          h: 9,
          title: "Заселение по годам",
          chart: "bar",
          group: "Проживает с",
          bucket: "year",
          limit: 12
        )
      end

      page("Счётчики", slug: "meters", period: "month") do |p|
        p.form(
          @readings,
          w: 8,
          h: 13,
          title: "Передать показания",
          columns: %w[
            Счётчик
            Квартира
            Дата
            Ресурс
            Предыдущее
            Текущее
            Передал
            Способ
          ],
          submit: "Передать",
          success: "Показания приняты"
        )
        p.table(
          @readings,
          w: 16,
          h: 13,
          title: "Показания за период",
          columns: %w[
            Счётчик
            Дата
            Ресурс
            Предыдущее
            Текущее
            Расход
            Передал
            Способ
            Проверено
          ],
          sort: "Дата",
          dir: "desc",
          per: 10,
          create: false,
          edit: true,
          delete: false,
          search: true,
          date: "Дата"
        )
        p.row
        p.stat(@readings, w: 6, h: 8, title: "Передано за период", date: "Дата", compare: true)
        p.stat(
          @readings,
          w: 6,
          h: 8,
          title: "Не проверено",
          filters: [%w[Проверено ne true]],
          date: :none
        )
        p.pivot(
          @readings,
          w: 12,
          h: 8,
          title: "Способ передачи и ресурс",
          rows: "Способ",
          cols: "Ресурс",
          date: "Дата"
        )
        p.row
        p.table(
          @readings,
          w: 24,
          h: 8,
          title: "Мои показания",
          mine: true,
          columns: %w[Счётчик Дата Ресурс Текущее Расход],
          per: 5,
          create: false,
          edit: true,
          delete: false,
          search: false,
          date: "Дата",
          frame: "plain"
        )
      end

      page("Платежи", slug: "payments", period: "quarter") do |p|
        p.stat(
          @payments,
          w: 6,
          title: "Поступило",
          aggregate: "sum",
          field: "Сумма",
          date: "Дата",
          compare: true
        )
        p.stat(@payments, w: 6, title: "Платежей", date: "Дата", compare: true)
        p.stat(
          @payments,
          w: 6,
          title: "Средний платёж",
          aggregate: "avg",
          field: "Сумма",
          date: "Дата",
          compare: true
        )
        p.stat(
          @payments,
          w: 6,
          title: "Не проведено",
          aggregate: "sum",
          field: "Сумма",
          filters: [%w[Проведён ne true]],
          date: :none
        )
        p.row
        p.chart(
          @payments,
          w: 12,
          h: 10,
          title: "Поступления по месяцам, весь год",
          chart: "line",
          group: "Дата",
          bucket: "month",
          aggregate: "sum",
          field: "Сумма",
          limit: 12,
          date: :none
        )
        p.chart(
          @payments,
          w: 12,
          h: 10,
          title: "Способы оплаты",
          chart: "pie",
          group: "Способ",
          aggregate: "sum",
          field: "Сумма",
          date: "Дата"
        )
        p.row
        p.table(
          @payments,
          w: 16,
          h: 12,
          title: "Платежи",
          columns: [
            "Назначение",
            "Дата",
            "Сумма",
            "За месяц",
            "Способ",
            "Проведён",
            "Квитанция"
          ],
          per: 10,
          create: false,
          edit: true,
          delete: false,
          search: true,
          date: "Дата"
        )
        p.form(
          @payments,
          w: 8,
          h: 12,
          title: "Внести платёж",
          columns: [
            "Назначение",
            "Квартира",
            "Дата",
            "Сумма",
            "За месяц",
            "Способ",
            "Проведён",
            "Квитанция",
            "Комментарий"
          ],
          submit: "Провести",
          success: "Платёж записан"
        )
        p.row
        p.pivot(
          @payments,
          w: 24,
          h: 10,
          title: "Способ оплаты по месяцам",
          rows: "Способ",
          cols: "Дата",
          bucket: "month",
          aggregate: "sum",
          field: "Сумма",
          limit: 12,
          date: :none
        )
      end

      page("Собрания", slug: "meetings") do |p|
        p.table(
          @meetings,
          w: 16,
          h: 12,
          title: "Общие собрания собственников",
          columns: %w[
            Тема
            Дом
            Дата
            Начало
            Форма
            Кворум
            За
            Против
            Проголосовало
            Состоялось
            Протокол
          ],
          sort: "Дата",
          dir: "desc",
          per: 10,
          create: false,
          edit: true,
          delete: false,
          search: false
        )
        p.form(
          @meetings,
          w: 8,
          h: 12,
          title: "Запланировать собрание",
          columns: %w[
            Тема
            Дом
            Дата
            Начало
            Форма
            Повестка
            Инициатор
          ],
          submit: "Запланировать",
          success: "Собрание добавлено в план"
        )
        p.row
        p.stat(@meetings, w: 6, title: "Состоялось", filters: [%w[Состоялось eq true]])
        p.stat(
          @meetings,
          w: 6,
          title: "Средний кворум",
          aggregate: "avg",
          field: "Кворум",
          filters: [%w[Состоялось eq true]]
        )
        p.text(
          w: 12,
          h: 4,
          title: "Напоминание",
          body: "Уведомление о собрании вывешивается за 10 дней. Кворум: более 50 % голосов собственников. Решения о капремонте требуют двух третей."
        )
      end

      page("Подрядчики", slug: "contractors", visibility: "managers") do |p|
        p.stat(@contractors, w: 6, title: "Действующих", filters: [%w[Действующий eq true]])
        p.stat(
          @contractors,
          w: 6,
          title: "Договоры истекают в этом году",
          filters: [["Договор до", "within", "year"]]
        )
        p.stat(
          @contractors,
          w: 6,
          title: "Сумма договоров в год",
          aggregate: "sum",
          field: "Сумма договора",
          filters: [%w[Действующий eq true]]
        )
        p.stat(@contractors, w: 6, title: "Средняя оценка", aggregate: "avg", field: "Оценка")
        p.row
        p.table(
          @contractors,
          w: 24,
          h: 11,
          title: "Подрядчики",
          columns: [
            "Название",
            "ИНН",
            "Услуги",
            "Контактное лицо",
            "Телефон",
            "Email",
            "Сайт",
            "Договор до",
            "Сумма договора",
            "Оценка",
            "Действующий",
            "Договор"
          ],
          per: 8,
          create: true,
          edit: true,
          delete: true,
          search: true
        )
        p.row
        p.chart(
          @contractors,
          w: 12,
          h: 9,
          title: "Сумма договоров",
          chart: "bar",
          group: "Название",
          aggregate: "sum",
          field: "Сумма договора"
        )
        p.text(
          w: 12,
          h: 9,
          title: "Как выбираем подрядчика",
          body: "Три коммерческих предложения, проверка по ЕГРЮЛ и картотеке арбитражных дел, тестовый месяц. Оценку ставит главный инженер по итогам квартала: срок выезда, качество, документы. Ниже трёх звёзд два квартала подряд: договор не продлеваем."
        )
      end

      page("Сводка для руководства", slug: "summary", visibility: "managers", period: "month") do |
          p
        |
        p.stat(@requests, w: 6, title: "Заявок", date: "Создана", compare: true)
        p.stat(
          @requests,
          w: 6,
          title: "Аварийных",
          filters: [%w[Срочность eq Аварийная]],
          date: "Создана",
          compare: true
        )
        p.stat(
          @requests,
          w: 6,
          title: "Средняя оценка",
          aggregate: "avg",
          field: "Оценка",
          date: "Выполнена",
          compare: true
        )
        p.stat(
          @payments,
          w: 6,
          title: "Поступило",
          aggregate: "sum",
          field: "Сумма",
          date: "Дата",
          compare: true
        )
        p.row
        p.chart(
          @requests,
          w: 12,
          h: 10,
          title: "Заявки по исполнителям и статусам",
          chart: "bar",
          group: "Исполнитель",
          series: "Статус",
          date: "Создана"
        )
        p.chart(
          @requests,
          w: 12,
          h: 10,
          title: "Динамика за год",
          chart: "line",
          group: "Создана",
          bucket: "month",
          limit: 12,
          date: :none
        )
        p.row
        p.pivot(
          @requests,
          w: 12,
          h: 11,
          title: "Категории и срочность",
          rows: "Категория",
          cols: "Срочность",
          date: "Создана"
        )
        p.chart(
          @requests,
          w: 12,
          h: 11,
          title: "Платные работы по категориям",
          chart: "bar",
          group: "Категория",
          aggregate: "sum",
          field: "Стоимость",
          filters: [%w[Платная eq true]],
          date: "Выполнена"
        )
        p.row
        p.people(@requests, w: 8, h: 9, title: "Кто вносит заявки", action: "create")
        p.timeline(w: 16, h: 9, title: "Все события по дням")
        p.row
        p.latest(
          @requests,
          w: 8,
          h: 10,
          title: "Последние изменения заявок",
          action: "update",
          limit: 10
        )
        p.table(
          @requests,
          w: 16,
          h: 10,
          title: "Самые дорогие работы",
          columns: %w[
            Номер
            Квартира
            Категория
            Исполнитель
            Выполнена
            Стоимость
            Оценка
            Вложения
          ],
          sort: "Стоимость",
          dir: "desc",
          per: 8,
          create: false,
          edit: false,
          delete: false,
          search: false,
          date: "Выполнена",
          filters: [%w[Платная eq true]]
        )
        p.row
        p.stat(
          @requests,
          w: 8,
          h: 4,
          title: "Заявки, которые внёс я",
          mine: true,
          date: "Создана",
          frame: "plain"
        )
        p.stat(
          @readings,
          w: 8,
          h: 4,
          title: "Показаний за период",
          date: "Дата",
          compare: true,
          frame: "plain"
        )
        p.stat(@residents, w: 8, h: 4, title: "Новых жителей", date: :added, compare: true, frame: "plain")
      end

      page("Регламент", slug: "reglament", in_menu: false) do |p|
        p.text(
          w: 12,
          h: 9,
          title: "Сроки по срочности",
          body: "Аварийная: течь, отсутствие света или воды, застрявший лифт. Выезд в течение 2 часов круглосуточно, устранение или локализация в тот же день.\nСрочная: нет отопления в отдельной квартире, неисправен домофон, сломан доводчик. Выезд на следующий рабочий день.\nОбычная: плановые работы, мелкий ремонт, уборка. До 3 рабочих дней, визит согласуется с жильцом."
        )
        p.image(
          w: 12,
          h: 9,
          title: "Шкала срочности",
          fit: "contain",
          upload: [
            "srochnost.png",
            Assets.legend(
              [
                ["Аварийная · 2 часа", "#dc2626"],
                ["Срочная · 1 рабочий день", "#f59e0b"],
                ["Обычная · 3 рабочих дня", "#0f766e"]
              ]
            )
          ]
        )
        p.row
        p.text(
          w: 8,
          h: 8,
          title: "Приём заявки",
          body: "Диспетчер записывает адрес, суть, телефон и удобное время визита. Аварийные заявки сразу передаются исполнителю по телефону, остальные назначает главный инженер утром."
        )
        p.text(
          w: 8,
          h: 8,
          title: "Закрытие заявки",
          body: "Исполнитель ставит статус «Выполнена», дату и, для платных работ, стоимость и акт. Диспетчер на следующий день звонит жильцу и записывает оценку от 1 до 5."
        )
        p.text(
          w: 8,
          h: 8,
          title: "Показания счётчиков",
          body: "Принимаются до 25 числа каждого месяца. Показания проверяются раз в полгода при обходе; расход больше двукратного среднего перепроверяется в тот же месяц."
        )
        p.row
        p.link(w: 6, h: 3, title: "В диспетчерскую", page: "dispatch")
        p.link(
          w: 6,
          h: 3,
          title: "Жилищный кодекс",
          href: "https://www.consultant.ru/document/cons_doc_LAW_51057/"
        )
        p.image(
          w: 12,
          h: 8,
          title: "Метро «Проспект Просвещения»",
          url: PHOTOS[:metro],
          fit: "cover"
        )
      end
    end
  end
end
