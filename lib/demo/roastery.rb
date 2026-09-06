module Demo
  class Roastery < Workspace
    LOCALE = "en"
    TIME_ZONE = "America/Los_Angeles"
    ACCENT = "#b45309"
    START = 330
    WIKI = "https://thumb.wikimedia.org/wikipedia/commons/thumb"
    PHOTOS = {
      ethiopia: "#{WIKI}/5/59/Irgachefe_coffee%E3%80%81Ethiopia.jpg/960px-Irgachefe_coffee%E3%80%81Ethiopia.jpg",
      kenya: "#{WIKI}/2/2d/Coffee_berries_in_Kisii_Kenya.jpg/500px-Coffee_berries_in_Kisii_Kenya.jpg",
      colombia: "#{WIKI}/5/5d/Coffee_farm_in_Colombia.jpg/960px-Coffee_farm_in_Colombia.jpg",
      guatemala: "#{WIKI}/e/e5/Coffee_Farm_%2845255016475%29.jpg/960px-Coffee_Farm_%2845255016475%29.jpg",
      honduras: "#{WIKI}/8/8b/Coffee_Farm_%2845353382114%29.jpg/960px-Coffee_Farm_%2845353382114%29.jpg",
      brazil: "#{WIKI}/7/79/Coffee_Farm.jpg/960px-Coffee_Farm.jpg",
      cherries: "#{WIKI}/7/74/Coffee_arabica_cherry.jpg/960px-Coffee_arabica_cherry.jpg",
      ripeness: "#{WIKI}/e/e3/Coffee_cherries_of_varying_ripeness%2C_on_a_tree_in_Colombia_%28by_Brian_Smith%29.jpg/" \
        "960px-Coffee_cherries_of_varying_ripeness%2C_on_a_tree_in_Colombia_%28by_Brian_Smith%29.jpg",
      green: "#{WIKI}/c/c5/Green_Bean_Coffee.jpg/960px-Green_Bean_Coffee.jpg",
      probat: "#{WIKI}/e/e8/Probat_%28Heart_Coffee_Roasters%29.jpg/960px-Probat_%28Heart_Coffee_Roasters%29.jpg",
      detail: "#{WIKI}/f/fa/Probat_Roaster_Detail.jpg/960px-Probat_Roaster_Detail.jpg",
      roasters: "#{WIKI}/f/f5/Probat_Roasters.jpg/960px-Probat_Roasters.jpg",
      oregon: "#{WIKI}/5/5e/Last_Stand_Coffee_Roaster_%28Eugene%2C_Oregon%29.jpg/" \
        "960px-Last_Stand_Coffee_Roaster_%28Eugene%2C_Oregon%29.jpg",
      cupping: "#{WIKI}/e/e0/Coffee_Cupping-1.jpg/960px-Coffee_Cupping-1.jpg",
      cupping2: "#{WIKI}/4/4b/Coffee_Cupping-2.jpg/960px-Coffee_Cupping-2.jpg",
      diedrich: "#{WIKI}/b/b7/DIEDRICH_infrared_drum_coffee_roaster.jpg/960px-DIEDRICH_infrared_drum_coffee_roaster.jpg"
    }.freeze
    WEATHER = "https://api.open-meteo.com/v1/forecast?latitude=45.52&longitude=-122.68&current_weather=true"
    RATES = "https://open.er-api.com/v6/latest/USD"
    LOGO = <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" rx="14" fill="#b45309"/><path d="M32 11c7 9 13 14 13 24a13 13 0 0 1-26 0c0-6 3-9 6-12 0 4 2 7 4 8-1-8 1-14 3-20z" fill="#fde68a"/></svg>
    SVG
    NOTES = [
      "Blueberry",
      "Chocolate",
      "Citrus",
      "Floral",
      "Caramel",
      "Stone fruit",
      "Nutty",
      "Winey",
      "Honey",
      "Black tea"
    ].freeze
    LEVELS = ["Light", "Medium-light", "Medium", "Medium-dark", "Dark"].freeze
    COUNTRIES = %w[Ethiopia Kenya Rwanda Colombia Guatemala Honduras Brazil Peru Indonesia].freeze
    VARIETIES = %w[Heirloom SL28 Bourbon Caturra Castillo Geisha Typica Catuai Pacamara].freeze
    PROCESSES = %w[Washed Natural Honey Anaerobic].freeze
    STATUSES = %w[New Roasting Packed Delivered Paid Cancelled].freeze
    CHANNELS = ["Wholesale", "Online shop", "Farmers market", "Subscription"].freeze
    ROLES = ["Owner", "Head roaster", "Roaster", "Barista trainer", "Sales", "Delivery", "Operations"].freeze
    CERTS = ["Q Grader", "SCA Roasting", "SCA Brewing", "Food handler card", "Driver's license"].freeze
    DROP = {
      "Light" => 196..201,
      "Medium-light" => 201..205,
      "Medium" => 205..210,
      "Medium-dark" => 210..215,
      "Dark" => 215..222
    }.freeze
    LOSS = {"Light" => 0.125, "Medium-light" => 0.135, "Medium" => 0.145, "Medium-dark" => 0.16, "Dark" => 0.175}.freeze
    ORDER_NOTES = [
      "Leave at the back door",
      "Call on arrival",
      "Include tasting cards",
      "Grind for batch brew",
      "Rush: opening event on Friday",
      "Deliver before 8:00"
    ].freeze
    FAIL_NOTES = [
      "Baked: development too slow, flat cup",
      "Scorched, tipping on the beans",
      "Underdeveloped, grassy finish",
      "Crashed after first crack, papery"
    ].freeze
    OK_NOTES = [
      "Clean and sweet, ready in 5 days",
      "Development slightly stretched, still fine",
      "Bright, a touch sharp when fresh",
      "Textbook curve"
    ].freeze

    def build
      company(
        name: "Ember & Oak Roasters",
        footer: "Ember & Oak Coffee Roasters · 2140 SE Division St, Portland, OR 97202 · Mon–Sat 7:00–17:00 · +1 503 555 0142",
        time_zone: TIME_ZONE,
        currency: "USD",
        accent: ACCENT,
        upload_kinds: "documents",
        upload_limit: 20,
        logo: LOGO
      )
      people
      logged(at(today - START - 10, 9, 0)) { as(@maya) { things } }
      say("Farms, team, equipment, lots, products, clients")
      farms
      team
      equipment
      lots
      products
      clients
      say("Roasts")
      roasts
      say("Orders")
      orders
      corrections
      say("Pages")
      logged(at(today - START - 8, 14, 0)) { as(@daniel) { pages } }
      logged(at(today - 1, 17, 30)) { as(@daniel) { Overview.build(@orders) } }
    end

    private

    def people
      @maya = person("Maya Lindqvist", "admin@metable.local", "admin")
      @daniel = person("Daniel Okafor", "manager@metable.local", "manager", by: @maya)
      @hannah = person("Hannah Park", "hannah@metable.local", "manager", by: @maya)
      @sofia = person("Sofia Reyes", "sofia@metable.local", "user", by: @daniel)
      @tom = person("Tom Brennan", "user@metable.local", "user", by: @daniel)
      @priya = person("Priya Natarajan", "priya@metable.local", "user", by: @hannah)
      @lukas = person("Lukas Weber", "lukas@metable.local", "user", by: @hannah, locale: "de")
    end

    def things
      @farms = thing("Farm") do |t|
        t.text("Name", required: true)
        t.choice("Country", COUNTRIES)
        t.text("Region")
        t.text("Producer")
        t.integer("Altitude, m")
        t.multi_choice("Certifications", ["Organic", "Fair Trade", "Rainforest Alliance", "Bird Friendly"])
        t.boolean("Direct trade")
        t.date("Partner since")
        t.url("About the region")
        t.image("Photo")
        t.long_text("Notes")
      end

      @team = thing("Team member") do |t|
        t.text("Name", required: true)
        t.choice("Role", ROLES)
        t.email("Email")
        t.phone("Phone")
        t.date("Started")
        rate = t.money("Hourly rate")
        t.computed("Day rate", [rate, "*", 8])
        t.multi_choice("Certifications", CERTS)
        t.date("Birthday")
        t.boolean("Active")
      end

      @equipment = thing("Equipment") do |t|
        t.text("Name", required: true)
        t.choice("Category", ["Roaster", "Grinder", "Espresso machine", "Scale", "Packaging", "Delivery van"])
        t.text("Maker")
        t.secret("Serial number")
        t.date("Purchased")
        price = t.money("Price", currency: "EUR")
        t.computed("Monthly depreciation", [price, "/", 60])
        last = t.date("Last service")
        interval = t.integer("Service interval, days")
        t.computed("Next service", [last, "+", interval])
        t.choice("Status", ["Working", "Needs service", "Retired"])
        t.files("Manual")
        t.image("Photo")
      end

      @lots = thing("Green lot") do |t|
        t.text("Lot", required: true)
        t.reference("Farm", @farms, required: true)
        t.choice("Variety", VARIETIES)
        t.choice("Process", PROCESSES)
        t.date("Harvest")
        t.date("Arrived")
        weight = t.decimal("Weight, kg")
        t.decimal("Remaining, kg")
        cost = t.money("Cost per kg")
        t.computed("Total cost", [weight, "*", cost])
        t.computed("Sacks of 60 kg", [weight, "/", 60])
        t.percent("Moisture")
        t.decimal("Cupping score")
        t.multi_choice("Flavor notes", NOTES)
        t.boolean("In stock")
        t.color("Tag color")
        t.files("Documents")
      end

      @roasts = thing("Roast") do |t|
        t.text("Batch", required: true)
        t.reference("Lot", @lots, required: true)
        t.date("Roasted on", required: true)
        t.time("Started at")
        t.reference("Roasted by", @team)
        t.reference("Machine", @equipment)
        green = t.decimal("Green weight, kg")
        roasted = t.decimal("Roasted weight, kg")
        t.computed("Weight loss, kg", [green, "-", roasted])
        t.computed("Bags of 250 g", [roasted, "*", 4])
        t.choice("Roast level", LEVELS)
        t.integer("Drop temperature, °C")
        t.decimal("Duration, min")
        t.rating("QC score")
        t.boolean("Passed QC")
        t.long_text("Notes")
        t.files("Profile")
      end

      @products = thing("Product") do |t|
        t.text("Name", required: true)
        t.choice("Kind", ["Single origin", "Blend", "Espresso", "Decaf"])
        t.reference("Lot", @lots)
        t.integer("Bag size, g")
        retail = t.money("Retail price")
        wholesale = t.money("Wholesale price")
        t.computed("Margin per bag", [retail, "-", wholesale])
        t.choice("Roast level", LEVELS)
        t.multi_choice("Tasting notes", NOTES)
        t.color("Label color")
        t.files("Label")
        t.url("Shop page")
        t.boolean("Active")
        t.date("Launched")
      end

      @clients = thing("Client") do |t|
        t.text("Name", required: true)
        t.choice("Type", ["Café", "Restaurant", "Grocery", "Office", "Hotel", "Online"])
        t.text("Contact")
        t.email("Email")
        t.phone("Phone")
        t.long_text("Address")
        t.text("Neighborhood")
        t.url("Map")
        t.date("Since")
        t.reference("Account manager", @team)
        t.integer("Payment terms, days")
        t.percent("Discount")
        t.rating("Rating")
        t.boolean("Active")
        t.secret("Door code")
        t.color("Brand color")
        t.files("Contract")
        t.long_text("Notes")
      end

      @orders = thing("Order") do |t|
        t.text("Number", required: true)
        t.reference("Client", @clients, required: true)
        placed = t.datetime("Placed", required: true)
        t.choice("Channel", CHANNELS)
        t.choice("Status", STATUSES)
        deliver = t.date("Deliver on")
        t.time("Delivery window from")
        t.reference("Delivered by", @team)
        t.money("Amount")
        t.boolean("Paid")
        t.date("Paid on")
        t.computed("Days to deliver", [deliver, "-", placed])
        t.files("Invoice")
        t.long_text("Notes")
      end

      @lines = thing("Order line") do |t|
        t.text("Item", required: true)
        t.reference("Order", @orders, required: true)
        t.reference("Product", @products, required: true)
        qty = t.decimal("Quantity, kg")
        price = t.money("Unit price per kg")
        t.computed("Line total", [qty, "*", price])
      end
    end

    def farms
      rows = [
        [
          "Uraga Cooperative",
          "Ethiopia",
          "Guji",
          "Uraga washing station, 1 200 smallholders",
          2100,
          ["Organic"],
          true,
          Date.new(2022, 3, 10),
          "Guji_Zone",
          :ethiopia,
          "Heirloom varieties, naturals dried on raised beds for 18 to 21 days. Samples arrive in January."
        ],
        [
          "Gatomboya Factory",
          "Kenya",
          "Nyeri",
          "Barichu Farmers Cooperative Society",
          1750,
          [],
          false,
          Date.new(2023, 1, 15),
          "Nyeri_County",
          :kenya,
          "Bought at the Nairobi auction through our importer. Double washed, soaked for 24 hours."
        ],
        [
          "Huye Mountain",
          "Rwanda",
          "Huye",
          "Huye Mountain Coffee",
          1900,
          ["Fair Trade", "Rainforest Alliance"],
          true,
          Date.new(2024, 6, 1),
          "Huye_District",
          :ripeness,
          "Red Bourbon from smallholders around the washing station. Fully washed, 12-hour dry fermentation."
        ],
        [
          "Finca La Esperanza",
          "Colombia",
          "Huila",
          "Familia Rodríguez",
          1800,
          ["Organic", "Bird Friendly"],
          true,
          Date.new(2021, 9, 20),
          "Huila_Department",
          :colombia,
          "Two harvests a year. The Geisha plot is 0.4 ha on the upper ridge; we take the whole micro-lot."
        ],
        [
          "Finca Santa Lucía",
          "Guatemala",
          "Antigua",
          "Familia Méndez",
          1650,
          ["Rainforest Alliance"],
          true,
          Date.new(2020, 11, 5),
          "Antigua_Guatemala",
          :guatemala,
          "Volcanic soils below Agua volcano, shade-grown under gravilea. Honey lots since 2024."
        ],
        [
          "Cooperativa Montaña Verde",
          "Honduras",
          "Marcala",
          "COMV, 340 members",
          1500,
          ["Organic", "Fair Trade"],
          false,
          Date.new(2023, 4, 12),
          "Marcala",
          :honduras,
          "Base of the Morning Fog blend. Consistent and chocolatey, arrives in March by container."
        ],
        [
          "Fazenda Boa Vista",
          "Brazil",
          "Cerrado Mineiro",
          "Família Andrade",
          1150,
          ["Rainforest Alliance"],
          false,
          Date.new(2019, 8, 1),
          "Coffee_production_in_Brazil",
          :brazil,
          "Mechanically harvested naturals, patio dried. Our espresso base, yearly contract of 30 bags."
        ],
        [
          "Cooperativa Valle Alto",
          "Peru",
          "Cajamarca",
          "Valle Alto, 210 families",
          1850,
          ["Organic", "Fair Trade"],
          false,
          Date.new(2024, 2, 20),
          "Department_of_Cajamarca",
          :cherries,
          "Typica and Caturra from small plots in Jaén province. Sweet and clean, good for filter."
        ],
        [
          "Kerinci Highlands Collective",
          "Indonesia",
          "Kerinci, Sumatra",
          "Kerinci farmers group",
          1400,
          [],
          true,
          Date.new(2025, 5, 14),
          "Kerinci_Regency",
          :green,
          "Fully washed instead of the usual wet-hulled process, so the cup is cleaner. First direct contract in 2025."
        ]
      ]
      @farm_rows = {}
      rows.each_with_index do |(name, country, region, producer, altitude, certs, direct, since, wiki, photo, notes), i|
        @farm_rows[name] = add(
          @farms,
          @maya,
          at(today - START - 9 + i / 3, 10, 5 * i),
          {
            "Name" => name,
            "Country" => country,
            "Region" => region,
            "Producer" => producer,
            "Altitude, m" => altitude,
            "Certifications" => certs,
            "Direct trade" => direct,
            "Partner since" => since,
            "About the region" => "https://en.wikipedia.org/wiki/#{wiki}",
            "Photo" => PHOTOS[photo],
            "Notes" => notes
          }
        )
      end
    end

    def team
      rows = [
        [
          "Maya Lindqvist",
          "Owner",
          "maya",
          "0142",
          Date.new(2018, 3, 1),
          45.0,
          ["Q Grader", "SCA Roasting"],
          Date.new(1984, 5, 12),
          true
        ],
        [
          "Daniel Okafor",
          "Head roaster",
          "daniel",
          "0143",
          Date.new(2019, 2, 11),
          34.0,
          ["Q Grader", "SCA Roasting", "Food handler card"],
          Date.new(1988, 9, 3),
          true
        ],
        [
          "Hannah Park",
          "Operations",
          "hannah",
          "0144",
          Date.new(2020, 8, 17),
          29.5,
          ["Food handler card", "Driver's license"],
          Date.new(1991, 1, 27),
          true
        ],
        [
          "Sofia Reyes",
          "Barista trainer",
          "sofia",
          "0145",
          Date.new(2021, 4, 5),
          26.0,
          ["SCA Brewing", "Food handler card"],
          Date.new(1994, 11, 30),
          true
        ],
        [
          "Tom Brennan",
          "Roaster",
          "tom",
          "0146",
          Date.new(2022, 9, 12),
          24.5,
          ["SCA Roasting", "Food handler card"],
          Date.new(1996, 6, 8),
          true
        ],
        [
          "Priya Natarajan",
          "Sales",
          "priya",
          "0147",
          Date.new(2023, 1, 9),
          25.0,
          ["SCA Brewing"],
          Date.new(1992, 2, 14),
          true
        ],
        [
          "Lukas Weber",
          "Delivery",
          "lukas",
          "0148",
          Date.new(2023, 10, 2),
          22.0,
          ["Driver's license", "Food handler card"],
          Date.new(1990, 7, 21),
          true
        ],
        [
          "Rosa Delgado",
          "Roaster",
          "rosa",
          "0149",
          today - 100,
          23.5,
          ["Food handler card"],
          Date.new(1998, 3, 15),
          true
        ],
        [
          "Ben Carter",
          "Delivery",
          "ben",
          "0150",
          Date.new(2022, 3, 14),
          21.5,
          ["Driver's license"],
          Date.new(1987, 12, 2),
          false
        ]
      ]
      @team_rows = {}
      rows.each_with_index do |(name, role, local, phone, started, rate, certs, birthday, active), i|
        @team_rows[name] = add(
          @team,
          @maya,
          at(today - START - 6, 9, 10 + i),
          {
            "Name" => name,
            "Role" => role,
            "Email" => "#{local}@ember-oak.example.com",
            "Phone" => "+1 503 555 #{phone}",
            "Started" => started,
            "Hourly rate" => rate,
            "Certifications" => certs,
            "Birthday" => birthday,
            "Active" => active
          }
        )
      end
    end

    def equipment
      rows = [
        [
          "Probat P12",
          "Roaster",
          "Probat",
          "P12-2019-04471",
          Date.new(2019, 5, 20),
          38_500,
          today - 40,
          90,
          "Working",
          :probat,
          true
        ],
        [
          "Giesen W6A",
          "Roaster",
          "Giesen",
          "W6A-22-0318",
          Date.new(2022, 3, 11),
          14_800,
          today - 120,
          180,
          "Working",
          :detail,
          true
        ],
        [
          "Mahlkönig EK43",
          "Grinder",
          "Mahlkönig",
          "EK43-2021-77120",
          Date.new(2021, 6, 2),
          2_650,
          today - 200,
          365,
          "Working",
          nil,
          false
        ],
        [
          "La Marzocco Linea PB",
          "Espresso machine",
          "La Marzocco",
          "LPB-3G-2020-0921",
          Date.new(2020, 10, 14),
          11_900,
          today - 95,
          90,
          "Working",
          nil,
          true
        ],
        [
          "Ohaus Ranger 7000",
          "Scale",
          "Ohaus",
          "R71-4410-2021",
          Date.new(2021, 2, 1),
          1_200,
          today - 300,
          365,
          "Working",
          nil,
          false
        ],
        [
          "Ford Transit Connect",
          "Delivery van",
          "Ford",
          "NM0LS7E70J1350021",
          Date.new(2018, 11, 30),
          21_500,
          today - 170,
          180,
          "Working",
          nil,
          false
        ],
        [
          "Audion Sealboy 235",
          "Packaging",
          "Audion",
          "SB235-19-2211",
          Date.new(2019, 7, 9),
          640,
          today - 60,
          365,
          "Working",
          nil,
          true
        ],
        [
          "Toper TKM-SX 5",
          "Roaster",
          "Toper",
          "TKM5-2015-0088",
          Date.new(2015, 4, 3),
          9_800,
          Date.new(2022, 1, 10),
          180,
          "Retired",
          :roasters,
          false
        ]
      ]
      @equipment_rows = {}
      rows
        .each_with_index do |
            (name, category, maker, serial, purchased, price, service, interval, status, photo, manual),
            i
          |
          @equipment_rows[name] = add(
            @equipment,
            @hannah,
            at(today - START - 5, 11, 3 * i),
            {
              "Name" => name,
              "Category" => category,
              "Maker" => maker,
              "Serial number" => serial,
              "Purchased" => purchased,
              "Price" => price,
              "Last service" => service,
              "Service interval, days" => interval,
              "Status" => status,
              "Manual" => (manual ? [manual_pdf(name, maker, category)] : nil),
              "Photo" => (photo && PHOTOS[photo])
            }
          )
        end
    end

    def manual_pdf(name, maker, category)
      pdf(
        @equipment,
        "#{name.parameterize}-manual.pdf",
        "#{name} · Operating manual (excerpt)",
        [
          "#{maker} · #{category}",
          "",
          "Daily: empty the chaff collector, wipe the cooling tray, check the exhaust for build-up.",
          "Weekly: clean the drum face and the sampling spoon, test the emergency stop.",
          "Quarterly: full service by a certified technician, bearing grease and belt tension.",
          "",
          "Never leave the machine unattended while beans are in the drum.",
          "Keep a fire blanket and a CO2 extinguisher within reach of the operator."
        ]
      )
    end

    def lots
      rows = [
        [
          "ET-26-014 Uraga Natural",
          "Uraga Cooperative",
          "Heirloom",
          "Natural",
          Date.new(2025, 12, 10),
          160,
          690,
          212,
          9.4,
          10.8,
          87.5,
          ["Blueberry", "Floral", "Winey"],
          "#7c3aed"
        ],
        [
          "ET-26-015 Uraga Washed",
          "Uraga Cooperative",
          "Heirloom",
          "Washed",
          Date.new(2025, 12, 20),
          160,
          345,
          60,
          8.9,
          10.5,
          86.75,
          ["Citrus", "Floral", "Black tea"],
          "#a855f7"
        ],
        [
          "KE-26-003 Gatomboya AA",
          "Gatomboya Factory",
          "SL28",
          "Washed",
          Date.new(2026, 1, 8),
          120,
          300,
          118,
          11.2,
          10.9,
          88.0,
          ["Citrus", "Winey", "Stone fruit"],
          "#ef4444"
        ],
        [
          "RW-26-007 Huye Bourbon",
          "Huye Mountain",
          "Bourbon",
          "Washed",
          Date.new(2026, 5, 2),
          45,
          420,
          396,
          7.6,
          11.0,
          85.5,
          ["Caramel", "Citrus", "Honey"],
          "#f59e0b"
        ],
        [
          "CO-26-021 La Esperanza",
          "Finca La Esperanza",
          "Caturra",
          "Washed",
          Date.new(2026, 4, 15),
          70,
          700,
          455,
          7.1,
          10.6,
          86.0,
          ["Chocolate", "Caramel", "Stone fruit"],
          "#10b981"
        ],
        [
          "CO-25-088 La Esperanza Geisha",
          "Finca La Esperanza",
          "Geisha",
          "Washed",
          Date.new(2025, 10, 30),
          250,
          60,
          0,
          28.0,
          10.4,
          90.25,
          ["Floral", "Honey", "Black tea"],
          "#ec4899"
        ],
        [
          "GT-26-011 Santa Lucía Honey",
          "Finca Santa Lucía",
          "Pacamara",
          "Honey",
          Date.new(2026, 2, 14),
          95,
          480,
          210,
          8.3,
          10.7,
          86.5,
          ["Chocolate", "Honey", "Nutty"],
          "#f97316"
        ],
        [
          "GT-25-010 Santa Lucía Washed",
          "Finca Santa Lucía",
          "Caturra",
          "Washed",
          Date.new(2025, 2, 10),
          320,
          480,
          0,
          7.9,
          10.9,
          85.75,
          ["Chocolate", "Caramel", "Nutty"],
          "#fb923c"
        ],
        [
          "HN-26-004 Montaña Verde",
          "Cooperativa Montaña Verde",
          "Catuai",
          "Washed",
          Date.new(2026, 3, 1),
          80,
          1035,
          610,
          6.2,
          11.3,
          84.5,
          ["Chocolate", "Nutty", "Caramel"],
          "#84cc16"
        ],
        [
          "BR-26-002 Boa Vista Natural",
          "Fazenda Boa Vista",
          "Catuai",
          "Natural",
          Date.new(2025, 8, 20),
          300,
          1800,
          340,
          5.4,
          11.2,
          83.75,
          ["Chocolate", "Nutty", "Caramel"],
          "#a16207"
        ],
        [
          "BR-26-009 Boa Vista Anaerobic",
          "Fazenda Boa Vista",
          "Catuai",
          "Anaerobic",
          Date.new(2026, 7, 15),
          20,
          600,
          600,
          6.8,
          11.0,
          86.25,
          ["Winey", "Chocolate", "Stone fruit"],
          "#ca8a04"
        ],
        [
          "PE-26-006 Valle Alto",
          "Cooperativa Valle Alto",
          "Typica",
          "Washed",
          Date.new(2025, 7, 30),
          200,
          690,
          95,
          6.9,
          10.8,
          85.0,
          ["Caramel", "Citrus", "Nutty"],
          "#0ea5e9"
        ],
        [
          "ID-26-001 Kerinci",
          "Kerinci Highlands Collective",
          "Typica",
          "Washed",
          Date.new(2026, 6, 5),
          30,
          480,
          480,
          7.4,
          11.6,
          84.75,
          ["Chocolate", "Black tea", "Winey"],
          "#14b8a6"
        ],
        [
          "CO-26-030 La Esperanza Decaf",
          "Finca La Esperanza",
          "Castillo",
          "Washed",
          Date.new(2026, 3, 20),
          55,
          300,
          245,
          8.1,
          10.2,
          83.5,
          ["Chocolate", "Caramel"],
          "#64748b"
        ]
      ]
      @lot_rows = {}
      @lot_info = {}
      rows.each do |lot, farm, variety, process, harvest, ago, weight, remaining, cost, moisture, score, notes, color|
        arrived = [today - ago, today - START].max
        row = add(
          @lots,
          @daniel,
          at(arrived, 9, 30),
          {
            "Lot" => lot,
            "Farm" => @farm_rows[farm].key,
            "Variety" => variety,
            "Process" => process,
            "Harvest" => [harvest, arrived - 20].min,
            "Arrived" => arrived,
            "Weight, kg" => weight,
            "Remaining, kg" => weight,
            "Cost per kg" => cost,
            "Moisture" => moisture,
            "Cupping score" => score,
            "Flavor notes" => notes,
            "In stock" => true,
            "Tag color" => color,
            "Documents" => lot_documents(lot, farm, weight, moisture, score, notes)
          }
        )
        @lot_rows[lot] = row
        @lot_info[row.key] = {
          arrived: arrived,
          level: default_level(process, farm),
          decaf: lot.include?("Decaf"),
          sample: weight <= 60
        }
        stock_counts(row, arrived, weight, remaining)
      end
    end

    def default_level(process, farm)
      return "Medium" if farm.include?("Montaña") || farm.include?("Kerinci")
      return "Medium-dark" if farm.include?("Boa Vista") && process == "Natural"
      process == "Natural" ? "Light" : "Medium-light"
    end

    def lot_documents(lot, farm, weight, moisture, score, notes)
      code = lot.split.first
      [
        pdf(
          @lots,
          "#{code}-grading.pdf",
          "Green grading sheet · #{lot}",
          [
            "Farm: #{farm}",
            "Sample size: 350 g · screen 15 and above: #{between(88, 97)} %",
            "Defects: primary #{between(0, 1)}, secondary #{between(1, 6)}",
            "Moisture: #{moisture} % · water activity: 0.#{between(52, 58)}",
            "Density: #{between(690, 760)} g/L",
            "Cupping, SCA form: #{score}",
            "Notes: #{notes.map(&:downcase).join(", ")}",
            "",
            "Graded by Daniel Okafor, Ember & Oak Roasters"
          ]
        ),
        pdf(
          @lots,
          "#{code}-ico-certificate.pdf",
          "ICO certificate of origin",
          [
            "Mark: #{lot}",
            "Producer: #{farm}",
            "Net weight: #{weight} kg in #{(weight / 69.0).ceil} bags of GrainPro-lined jute",
            "Port of destination: Portland, OR, United States",
            "Consignee: Ember & Oak Coffee Roasters, 2140 SE Division St",
            "",
            "This certificate accompanies the shipment and is kept with the lot until it is fully roasted."
          ]
        )
      ]
    end

    def stock_counts(row, arrived, weight, remaining)
      firsts = ((arrived + 1)..today).select { |day| day.day == 1 }
      return if firsts.empty? || weight == remaining
      firsts.each_with_index do |day, i|
        value = (weight - (weight - remaining) * (i + 1) / firsts.size.to_f).round(1)
        attrs = {"Remaining, kg" => value}
        attrs["In stock"] = false if value <= 0
        change(@lots, row.key, @daniel, at(day, 8, 30), attrs)
      end
    end

    def products
      rows = [
        [
          "Morning Fog",
          "Blend",
          "HN-26-004 Montaña Verde",
          250,
          16.0,
          11.2,
          "Medium",
          ["Chocolate", "Caramel", "Nutty"],
          "#64748b",
          Date.new(2020, 3, 1),
          true
        ],
        [
          "Division Street Espresso",
          "Espresso",
          "BR-26-002 Boa Vista Natural",
          250,
          17.0,
          11.9,
          "Medium-dark",
          ["Chocolate", "Caramel"],
          "#7c2d12",
          Date.new(2019, 6, 15),
          true
        ],
        [
          "Uraga Natural",
          "Single origin",
          "ET-26-014 Uraga Natural",
          250,
          21.0,
          14.7,
          "Light",
          ["Blueberry", "Floral", "Winey"],
          "#7c3aed",
          today - 150,
          true
        ],
        [
          "Gatomboya AA",
          "Single origin",
          "KE-26-003 Gatomboya AA",
          250,
          22.0,
          15.4,
          "Light",
          ["Citrus", "Winey", "Stone fruit"],
          "#ef4444",
          today - 110,
          true
        ],
        [
          "La Esperanza",
          "Single origin",
          "CO-26-021 La Esperanza",
          250,
          18.5,
          12.95,
          "Medium-light",
          ["Chocolate", "Caramel", "Stone fruit"],
          "#10b981",
          today - 60,
          true
        ],
        [
          "Santa Lucía Honey",
          "Single origin",
          "GT-26-011 Santa Lucía Honey",
          250,
          19.5,
          13.65,
          "Medium-light",
          ["Chocolate", "Honey", "Nutty"],
          "#f97316",
          today - 85,
          true
        ],
        [
          "Huye Mountain",
          "Single origin",
          "RW-26-007 Huye Bourbon",
          250,
          19.0,
          13.3,
          "Medium-light",
          ["Caramel", "Citrus", "Honey"],
          "#f59e0b",
          today - 35,
          true
        ],
        [
          "Night Shift Decaf",
          "Decaf",
          "CO-26-030 La Esperanza Decaf",
          250,
          18.0,
          12.6,
          "Medium",
          ["Chocolate", "Caramel"],
          "#1e293b",
          today - 50,
          true
        ],
        [
          "Cold Brew Blend",
          "Blend",
          "BR-26-002 Boa Vista Natural",
          1000,
          48.0,
          33.6,
          "Medium-dark",
          ["Chocolate", "Nutty"],
          "#0f172a",
          Date.new(2023, 5, 1),
          true
        ],
        [
          "Geisha Reserve",
          "Single origin",
          "CO-25-088 La Esperanza Geisha",
          100,
          32.0,
          22.4,
          "Light",
          ["Floral", "Honey", "Black tea"],
          "#ec4899",
          today - 240,
          false
        ]
      ]
      @product_rows = {}
      @product_info = {}
      rows.each_with_index do |(name, kind, lot, bag, retail, wholesale, level, notes, color, launched, active), i|
        created = [launched, today - START + 1].max
        row = add(
          @products,
          @sofia,
          at(created, 12, i),
          {
            "Name" => name,
            "Kind" => kind,
            "Lot" => @lot_rows[lot].key,
            "Bag size, g" => bag,
            "Retail price" => retail,
            "Wholesale price" => wholesale,
            "Roast level" => level,
            "Tasting notes" => notes,
            "Label color" => color,
            "Label" => [
              png(
                @products,
                "#{name.parameterize}-label.png",
                Assets.picture(640, 400, color, Assets.shade(color, 0.45), "#{name} · #{kind} · #{bag} g")
              )
            ],
            "Shop page" => "https://ember-oak.example.com/shop/#{name.parameterize}",
            "Active" => true,
            "Launched" => launched
          }
        )
        @product_rows[name] = row
        @product_info[row.key] = {
          name: name,
          since: created,
          until: (active ? nil : today - 90),
          per_kg: (wholesale / (bag / 1000.0)).round(2),
          kind: kind
        }
        change(@products, row.key, @sofia, at(today - 90, 10, 20), {"Active" => false}) unless active
      end
    end

    def clients
      rows = [
        [
          "Bluebird Café",
          "Café",
          "Jenna Cole",
          "0101",
          "1730 NE Alberta St",
          "Alberta Arts",
          Date.new(2019, 4, 1),
          "Sofia Reyes",
          14,
          10,
          5,
          true,
          "4471#",
          "#2563eb",
          "Two Linea groups, weekly order on Mondays. Loves the Uraga."
        ],
        [
          "Steel Bridge Coffee",
          "Café",
          "Marcus Hill",
          "0102",
          "215 NW Couch St",
          "Old Town",
          Date.new(2020, 2, 10),
          "Sofia Reyes",
          14,
          8,
          4,
          true,
          nil,
          "#0ea5e9",
          "Batch brew only. Ask before changing the blend."
        ],
        [
          "Hawthorne Bakehouse",
          "Restaurant",
          "Ana Petrova",
          "0103",
          "3520 SE Hawthorne Blvd",
          "Hawthorne",
          Date.new(2020, 9, 15),
          "Priya Natarajan",
          30,
          5,
          4,
          true,
          nil,
          "#f59e0b",
          nil
        ],
        [
          "Alder & Vine",
          "Restaurant",
          "Owen Fitzgerald",
          "0104",
          "1010 SW Alder St",
          "Downtown",
          Date.new(2021, 5, 3),
          "Priya Natarajan",
          30,
          5,
          3,
          true,
          nil,
          "#7c3aed",
          "Pays late, remind after 30 days."
        ],
        [
          "Mt. Tabor Market",
          "Grocery",
          "Grace Lin",
          "0105",
          "6040 SE Belmont St",
          "Mt. Tabor",
          Date.new(2021, 11, 20),
          "Sofia Reyes",
          30,
          12,
          4,
          true,
          "2290#",
          "#10b981",
          "Retail bags on the shelf, restock Thursdays."
        ],
        [
          "Pearl District Grocers",
          "Grocery",
          "Henry Adeyemi",
          "0106",
          "1201 NW Lovejoy St",
          "Pearl District",
          Date.new(2022, 3, 8),
          "Priya Natarajan",
          30,
          12,
          5,
          true,
          nil,
          "#14b8a6",
          nil
        ],
        [
          "Northwest Tech Campus",
          "Office",
          "Chloe Bennett",
          "0107",
          "3300 NW Yeon Ave",
          "Northwest Industrial",
          Date.new(2022, 8, 1),
          "Priya Natarajan",
          30,
          0,
          4,
          true,
          "7712#",
          "#6366f1",
          "Deliver to the loading dock, ask for facilities."
        ],
        [
          "Riverfront Architects",
          "Office",
          "Samir Haddad",
          "0108",
          "1500 SW 1st Ave, Suite 800",
          "Downtown",
          Date.new(2023, 1, 16),
          "Sofia Reyes",
          30,
          0,
          4,
          true,
          nil,
          "#475569",
          nil
        ],
        [
          "Hotel Cascadia",
          "Hotel",
          "Isabel Moreno",
          "0109",
          "1001 SW Broadway",
          "Downtown",
          Date.new(2023, 6, 12),
          "Priya Natarajan",
          45,
          8,
          4,
          true,
          nil,
          "#b91c1c",
          "Breakfast service, 1 kg bags of Morning Fog."
        ],
        [
          "The Lodge at Sellwood",
          "Hotel",
          "Nate Kowalski",
          "0110",
          "8200 SE 13th Ave",
          "Sellwood",
          Date.new(2024, 2, 5),
          "Sofia Reyes",
          30,
          5,
          3,
          true,
          nil,
          "#92400e",
          nil
        ],
        [
          "Roost Coffee Bar",
          "Café",
          "Mia Sørensen",
          "0111",
          "4640 NE Fremont St",
          "Beaumont",
          Date.new(2024, 4, 22),
          "Sofia Reyes",
          14,
          10,
          5,
          true,
          "0518#",
          "#ea580c",
          "Rotating single origin every two weeks."
        ],
        [
          "Sunnyside Books & Beans",
          "Café",
          "Leo Tanaka",
          "0112",
          "3435 SE Belmont St",
          "Sunnyside",
          Date.new(2024, 9, 9),
          "Priya Natarajan",
          14,
          8,
          4,
          true,
          nil,
          "#0369a1",
          nil
        ],
        [
          "Fremont Diner",
          "Restaurant",
          "Rosa Alvarez",
          "0113",
          "2830 NE Fremont St",
          "Alameda",
          Date.new(2025, 1, 20),
          "Priya Natarajan",
          30,
          5,
          3,
          true,
          nil,
          "#be123c",
          nil
        ],
        [
          "Laurelhurst Deli",
          "Grocery",
          "Evan Brooks",
          "0114",
          "3111 E Burnside St",
          "Laurelhurst",
          Date.new(2025, 3, 17),
          "Sofia Reyes",
          30,
          10,
          4,
          true,
          nil,
          "#15803d",
          nil
        ],
        [
          "Portland Pour-Over Club",
          "Online",
          "Zoe Martin",
          "0115",
          "PO Box 2119",
          "Northwest",
          Date.new(2025, 5, 5),
          "Priya Natarajan",
          0,
          5,
          5,
          true,
          nil,
          "#9333ea",
          "Ships every second Tuesday."
        ],
        [
          "Beanbox Subscriptions",
          "Online",
          "Kai Nakamura",
          "0116",
          "2200 NW Quimby St",
          "Slabtown",
          Date.new(2025, 8, 11),
          "Priya Natarajan",
          0,
          15,
          4,
          true,
          nil,
          "#0f766e",
          nil
        ],
        [
          "Burnside Bagels",
          "Restaurant",
          "Dana Ortiz",
          "0117",
          "2135 E Burnside St",
          "Kerns",
          Date.new(2019, 10, 1),
          "Priya Natarajan",
          30,
          5,
          2,
          false,
          nil,
          "#a3a3a3",
          "Closed in spring. Kept for history."
        ],
        [
          "St. Johns Bistro",
          "Restaurant",
          "Fiona Walsh",
          "0118",
          "8620 N Lombard St",
          "St. Johns",
          today - 120,
          "Sofia Reyes",
          30,
          5,
          4,
          true,
          nil,
          "#4d7c0f",
          nil
        ],
        [
          "Kinship Co-working",
          "Office",
          "Aiden Murphy",
          "0119",
          "1140 SE 7th Ave",
          "Central Eastside",
          today - 2,
          "Sofia Reyes",
          30,
          0,
          nil,
          true,
          nil,
          "#1d4ed8",
          "Trial month, first delivery next week."
        ]
      ]
      @client_rows = {}
      @client_info = {}
      rows
        .each do |
            name,
            type,
            contact,
            phone,
            street,
            hood,
            since,
            manager,
            terms,
            discount,
            rating,
            active,
            door,
            color,
            notes
          |
          created = [since, today - START + 2].max
          address = "#{street}\nPortland, OR"
          query = URI.encode_www_form_component("#{street}, Portland, OR")
          row = add(
            @clients,
            (manager == "Sofia Reyes" ? @sofia : @priya),
            clock(created, 9, 17),
            {
              "Name" => name,
              "Type" => type,
              "Contact" => contact,
              "Email" => "#{contact.split.first.downcase}@#{name.parameterize}.example.com",
              "Phone" => "+1 503 555 #{phone}",
              "Address" => address,
              "Neighborhood" => hood,
              "Map" => "https://www.google.com/maps/search/?api=1&query=#{query}",
              "Since" => since,
              "Account manager" => @team_rows[manager].key,
              "Payment terms, days" => terms,
              "Discount" => discount,
              "Rating" => rating,
              "Active" => active,
              "Door code" => door,
              "Brand color" => color,
              "Contract" => (type == "Online" || !active ? nil : [contract_pdf(name, contact, since, terms, discount)]),
              "Notes" => notes
            }
          )
          @client_rows[name] = row
          @client_info[row.key] = {
            name: name,
            type: type,
            since: created,
            terms: terms,
            weight: rating || 3,
            active: active && name != "Kinship Co-working"
          }
        end
    end

    def contract_pdf(name, contact, since, terms, discount)
      pdf(
        @clients,
        "#{name.parameterize}-agreement.pdf",
        "Wholesale supply agreement",
        [
          "Between Ember & Oak Coffee Roasters and #{name}",
          "Signed for the client by #{contact} on #{I18n.l(since, format: :long)}",
          "",
          "Payment terms: #{terms} days from delivery",
          "Wholesale discount: #{discount} % off the list price",
          "Deliveries: weekly, free within Portland city limits",
          "Equipment: on loan while the account is active, serviced by the roastery",
          "",
          "Either side may end the agreement with 30 days notice."
        ]
      )
    end

    def roasts
      probat = @equipment_rows["Probat P12"].key
      giesen = @equipment_rows["Giesen W6A"].key
      counter = 0
      (today - START..today).each do |day|
        next unless day.tuesday? || day.thursday? || (day.friday? && day.cweek.even?)
        stock = @lot_info.select { |_, info| info[:arrived] <= day && day <= info[:arrived] + 260 }.keys
        next if stock.empty?
        n(between(3, 5)).times do |i|
          counter += 1
          key = pick(stock)
          info = @lot_info[key]
          sample = info[:sample] || chance(0.12)
          green = sample ? 3.0 : pick([12.0, 12.0, 12.0, 10.0, 8.0])
          level = shift_level(info[:level])
          loss = LOSS[level] + (@random.rand - 0.5) * 0.012
          roaster = weighted([["Daniel Okafor", 55], ["Tom Brennan", 35], ["Rosa Delgado", 10]])
          started = [at(day, 7, 0) + (i * 24).minutes, Time.current - 5.minutes].min
          batch = format("R-%04d", counter)
          duration = (DROP[level].min > 205 ? between(115, 140) : between(95, 118)) / 10.0
          drop = between(DROP[level].min, DROP[level].max)
          row = add(
            @roasts,
            (roaster == "Tom Brennan" ? @tom : @daniel),
            started,
            {
              "Batch" => batch,
              "Lot" => key,
              "Roasted on" => day,
              "Started at" => started.strftime("%H:%M"),
              "Roasted by" => @team_rows[roaster].key,
              "Machine" => (sample ? giesen : probat),
              "Green weight, kg" => green,
              "Roasted weight, kg" => (green * (1 - loss)).round(2),
              "Roast level" => level,
              "Drop temperature, °C" => drop,
              "Duration, min" => duration,
              "Profile" => (day >= today - 60 ? [profile_csv(batch, drop, duration)] : nil)
            }
          )
          next if day == today
          score = weighted([[5, 35], [4, 40], [3, 17], [2, 6], [1, 2]])
          change(
            @roasts,
            row.key,
            @daniel,
            at(day, 15, 10) + i.minutes,
            {
              "QC score" => score,
              "Passed QC" => score >= 3,
              "Notes" => (score <= 2 ? pick(FAIL_NOTES) : (chance(0.3) ? pick(OK_NOTES) : nil))
            }
          )
        end
      end
    end

    def shift_level(level)
      index = LEVELS.index(level) + weighted([[-1, 15], [0, 70], [1, 15]])
      LEVELS[index.clamp(0, LEVELS.size - 1)]
    end

    def profile_csv(batch, drop, duration)
      total = (duration * 60).round
      rows = [["second", "bean_temp_c", "drum_temp_c", "ror_c_per_min"]]
      previous = nil
      (0..total).step(15) do |second|
        temp = if second < 60
          (190 - (190 - 95) * second / 60.0).round(1)
        else
          k = 3.2 / (total - 60)
          (95 + (drop - 95) * (1 - Math.exp(-k * (second - 60))) / (1 - Math.exp(-k * (total - 60)))).round(1)
        end

        ror = previous ? ((temp - previous) * 4).round(1) : 0
        rows << [second, temp, (temp + 20 + between(0, 4)).round(1), ror]
        previous = temp
      end

      csv(@roasts, "#{batch}-profile.csv", rows)
    end

    def orders
      counter = 0
      (today - START..today).each do |day|
        weekend = day.saturday? || day.sunday?
        expected = (0.4 + (START - (today - day).to_i) * 0.0035) *
          (day.month == 12 ? 1.5 : 1) *
          (weekend ? 0.25 : 1) *
          scale
        count = expected.floor + (chance(expected - expected.floor) ? 1 : 0)
        count.times do |i|
          counter += 1
          order(day, counter, i, weekend)
        end
      end
    end

    def order(day, counter, index, weekend)
      candidates = @client_info.select { |_, info| info[:active] && info[:since] <= day }
      client_key = weighted(candidates.map { |key, info| [key, info[:weight]] })
      client = @client_info[client_key]
      now = Time.current
      placed = [clock(day, 7, 16) + index.minutes, now - 5.minutes].min
      seller = weighted([[@sofia, 45], [@priya, 35], [@daniel, 20]])
      channel = if client[:type] == "Online"
        weighted([["Online shop", 6], ["Subscription", 4]])
      else
        weekend ? "Farmers market" : "Wholesale"
      end

      products = @product_info
        .select { |_, info| info[:since] <= day && (info[:until].nil? || day < info[:until]) }
        .keys
      picked = products.sample(between(1, 3), random: @random)
      lines = picked.map { |key| [key, quantity(channel), @product_info[key][:per_kg]] }
      amount = lines.sum { |_, qty, price| qty * price }.round(2)
      number = format("SO-%s-%04d", day.strftime("%y"), counter)
      deliver = day + between(1, 4)
      row = add(
        @orders,
        seller,
        placed,
        {
          "Number" => number,
          "Client" => client_key,
          "Placed" => placed,
          "Channel" => channel,
          "Status" => "New",
          "Deliver on" => deliver,
          "Delivery window from" => pick(["08:00", "09:30", "11:00", "13:30"]),
          "Amount" => amount,
          "Paid" => false,
          "Notes" => (chance(0.15) ? pick(ORDER_NOTES) : nil)
        }
      )
      lines.each_with_index do |(key, qty, price), i|
        add(
          @lines,
          seller,
          placed + (i + 1).minutes,
          {
            "Item" => "#{number} · #{@product_info[key][:name]}",
            "Order" => row.key,
            "Product" => key,
            "Quantity, kg" => qty,
            "Unit price per kg" => price
          }
        )
      end

      return change(@orders, row.key, seller, placed + 1.hour, {"Status" => "Cancelled"}) if chance(0.03)
      packed = at([deliver - 1, day].max, 16, 20)
      change(@orders, row.key, @hannah, packed, {"Status" => "Packed"}) if packed <= now
      delivered = at(deliver, 10, 30) + index.minutes
      if delivered <= now
        driver = chance(0.8) ? "Lukas Weber" : "Ben Carter"
        attrs = {"Status" => "Delivered", "Delivered by" => @team_rows[driver].key}
        attrs["Invoice"] = [invoice_pdf(number, client[:name], deliver, lines, amount)] if deliver >= today - 45
        change(@orders, row.key, @lukas, delivered, attrs)
      end

      paid_on = deliver + client[:terms]
      return if paid_on > today || (client[:terms] >= 30 && chance(0.2))
      change(
        @orders,
        row.key,
        @priya,
        at(paid_on, 9, 15) + index.minutes,
        {"Status" => "Paid", "Paid" => true, "Paid on" => paid_on}
      )
    end

    def quantity(channel)
      case channel
      when "Wholesale"
        pick([1, 2, 2, 3, 4, 5, 6, 8]).to_f
      when "Farmers market"
        pick([1, 2, 3]).to_f
      else
        pick([0.25, 0.5, 0.5, 1.0])
      end
    end

    def invoice_pdf(number, client, deliver, lines, amount)
      pdf(
        @orders,
        "#{number}-invoice.pdf",
        "Invoice #{number}",
        [
          "Bill to: #{client}",
          "Delivered on #{I18n.l(deliver, format: :long)}",
          "",
          *lines.map { |key, qty, price|
            "#{@product_info[key][:name]} · #{qty} kg × $#{format("%.2f", price)} = $#{format("%.2f", qty * price)}"
          },
          "",
          "Total: $#{format("%.2f", amount)}",
          "Payable to Ember & Oak Coffee Roasters, 2140 SE Division St, Portland, OR 97202"
        ]
      )
    end

    def corrections
      last = @orders.records.order(:key).last
      dup = add(
        @orders,
        @priya,
        at(today - 9, 11, 5),
        {
          "Number" => "SO-#{today.strftime("%y")}-#{last.key}",
          "Client" => @client_rows["Bluebird Café"].key,
          "Placed" => at(today - 9, 11, 0),
          "Channel" => "Wholesale",
          "Status" => "New",
          "Amount" => 168.0,
          "Paid" => false,
          "Notes" => "Entered twice by mistake"
        }
      )
      remove(@orders, dup.key, @hannah, at(today - 9, 14, 2))
      kinship = @client_rows["Kinship Co-working"].key
      remove(@clients, kinship, @sofia, at(today - 1, 16, 40))
      restore(@clients, kinship, @maya, at(today - 1, 17, 5))
      change(
        @clients,
        @client_rows["Bluebird Café"].key,
        @sofia,
        at(today - 5, 10, 12),
        {"Phone" => "+1 503 555 0199", "Rating" => 5}
      )
      change(
        @equipment,
        @equipment_rows["La Marzocco Linea PB"].key,
        @hannah,
        at(today - 4, 8, 45),
        {"Status" => "Needs service"}
      )
      change(@lots, @lot_rows["KE-26-003 Gatomboya AA"].key, @daniel, at(today, 8, 5), {"Cupping score" => 88.25})
    end

    def pages
      page("Today", slug: "home", period: "week") do |p|
        p.text(
          w: 8,
          h: 4,
          title: "Welcome to Ember & Oak",
          body: "Roasting, green stock, wholesale and the team in one place. The period buttons at the top drive every number and chart on a page. Managers see two extra dashboards."
        )
        p.stat(@orders, w: 4, title: "Orders", date: "Placed", compare: true)
        p.stat(@roasts, w: 4, title: "Roasts", date: "Roasted on", compare: true)
        p.stat(
          @roasts,
          w: 4,
          title: "kg roasted",
          aggregate: "sum",
          field: "Roasted weight, kg",
          date: "Roasted on",
          compare: true
        )
        p.live(w: 4, title: "Portland now, °C", url: WEATHER, path: "current_weather.temperature", refresh: 600)
        p.row
        p.table(
          @orders,
          w: 16,
          h: 11,
          title: "To deliver",
          columns: ["Number", "Client", "Status", "Deliver on", "Delivery window from", "Amount", "Notes"],
          filters: [["Status", "ne", "Delivered"], ["Status", "ne", "Paid"], ["Status", "ne", "Cancelled"]],
          sort: "Deliver on",
          dir: "asc",
          per: 8,
          create: false,
          edit: true,
          delete: false,
          search: false,
          date: :none
        )
        p.latest(w: 8, h: 11, title: "Latest entries", limit: 12)
        p.row
        p.link(w: 4, h: 3, title: "Log a roast", page: "roasting")
        p.link(w: 4, h: 3, title: "New order", page: "wholesale")
        p.link(w: 4, h: 3, title: "Handbook", page: "handbook")
        p.live(w: 4, h: 3, title: "USD → EUR", url: RATES, path: "rates.EUR", refresh: 3600)
        p.stat(
          @lots,
          w: 8,
          h: 3,
          title: "kg of green in stock",
          aggregate: "sum",
          field: "Remaining, kg",
          filters: [["In stock", "eq", "true"]],
          date: :none,
          frame: "plain"
        )
        p.row
        p.image(w: 12, h: 8, title: "Cupping table, Tuesdays at 10:00", url: PHOTOS[:cupping], fit: "cover")
        p.image(w: 12, h: 8, title: "Probat P12, our workhorse since 2019", url: PHOTOS[:probat], fit: "cover")
      end

      page("Roasting log", slug: "roasting", period: "month") do |p|
        p.stat(@roasts, w: 6, title: "Roasts", date: "Roasted on", compare: true)
        p.stat(
          @roasts,
          w: 6,
          title: "kg roasted",
          aggregate: "sum",
          field: "Roasted weight, kg",
          date: "Roasted on",
          compare: true
        )
        p.stat(
          @roasts,
          w: 6,
          title: "Average QC score",
          aggregate: "avg",
          field: "QC score",
          date: "Roasted on",
          compare: true
        )
        p.stat(
          @roasts,
          w: 6,
          title: "Failed QC",
          filters: [["Passed QC", "eq", "false"]],
          date: "Roasted on",
          compare: true
        )
        p.row
        p.table(
          @roasts,
          w: 16,
          h: 13,
          title: "Roast log",
          columns: [
            "Batch",
            "Lot",
            "Roasted on",
            "Roasted by",
            "Roasted weight, kg",
            "Weight loss, kg",
            "Roast level",
            "QC score",
            "Passed QC",
            "Profile"
          ],
          sort: "Roasted on",
          dir: "desc",
          per: 10,
          create: false,
          edit: true,
          delete: false,
          search: true,
          date: "Roasted on"
        )
        p.form(
          @roasts,
          w: 8,
          h: 13,
          title: "Log a roast",
          columns: [
            "Batch",
            "Lot",
            "Roasted on",
            "Started at",
            "Roasted by",
            "Machine",
            "Green weight, kg",
            "Roasted weight, kg",
            "Roast level",
            "Drop temperature, °C",
            "Duration, min",
            "Notes",
            "Profile"
          ],
          submit: "Save roast",
          success: "Roast logged. Add the QC score after cupping."
        )
        p.row
        p.chart(
          @roasts,
          w: 12,
          h: 9,
          title: "kg roasted by lot",
          chart: "bar",
          group: "Lot",
          aggregate: "sum",
          field: "Roasted weight, kg",
          limit: 8,
          date: "Roasted on"
        )
        p.chart(
          @roasts,
          w: 12,
          h: 9,
          title: "Roasts by level and roaster",
          chart: "bar",
          group: "Roast level",
          series: "Roasted by",
          date: "Roasted on"
        )
        p.row
        p.table(
          @roasts,
          w: 24,
          h: 8,
          title: "My roasts",
          mine: true,
          columns: ["Batch", "Lot", "Roasted on", "Roasted weight, kg", "Roast level", "QC score"],
          per: 5,
          create: false,
          edit: true,
          delete: false,
          search: false,
          date: "Roasted on",
          frame: "plain"
        )
      end

      page("Green stock", slug: "green") do |p|
        p.stat(
          @lots,
          w: 6,
          title: "kg in stock",
          aggregate: "sum",
          field: "Remaining, kg",
          filters: [["In stock", "eq", "true"]]
        )
        p.stat(@lots, w: 6, title: "Lots in stock", filters: [["In stock", "eq", "true"]])
        p.stat(@lots, w: 6, title: "Lots above 86 points", filters: [["Cupping score", "gt", "86"]])
        p.stat(@lots, w: 6, title: "Highest cost per kg", aggregate: "max", field: "Cost per kg")
        p.row
        p.table(
          @lots,
          w: 24,
          h: 12,
          title: "Lots",
          columns: [
            "Lot",
            "Farm",
            "Variety",
            "Process",
            "Arrived",
            "Weight, kg",
            "Remaining, kg",
            "Cost per kg",
            "Total cost",
            "Moisture",
            "Cupping score",
            "Flavor notes",
            "In stock",
            "Tag color",
            "Documents"
          ],
          sort: "Arrived",
          dir: "desc",
          per: 8,
          create: true,
          edit: true,
          delete: false,
          search: true
        )
        p.row
        p.pivot(
          @lots,
          w: 12,
          h: 10,
          title: "kg on hand by farm and process",
          rows: "Farm",
          cols: "Process",
          aggregate: "sum",
          field: "Remaining, kg",
          filters: [["In stock", "eq", "true"]]
        )
        p.chart(
          @lots,
          w: 12,
          h: 10,
          title: "Cupping score by farm",
          chart: "bar",
          group: "Farm",
          aggregate: "avg",
          field: "Cupping score",
          limit: 9
        )
        p.row
        p.table(
          @farms,
          w: 16,
          h: 10,
          title: "Farms",
          columns: [
            "Name",
            "Country",
            "Region",
            "Producer",
            "Altitude, m",
            "Certifications",
            "Direct trade",
            "About the region",
            "Photo"
          ],
          per: 9,
          create: true,
          edit: true,
          delete: false,
          search: true
        )
        p.image(w: 8, h: 10, title: "Cherries at La Esperanza", url: PHOTOS[:ripeness], fit: "cover")
      end

      page("Wholesale", slug: "wholesale", period: "quarter") do |p|
        p.stat(@orders, w: 6, title: "Orders", date: "Placed", compare: true, filters: [["Status", "ne", "Cancelled"]])
        p.stat(
          @orders,
          w: 6,
          title: "Revenue",
          aggregate: "sum",
          field: "Amount",
          date: "Placed",
          compare: true,
          filters: [["Status", "ne", "Cancelled"]]
        )
        p.stat(
          @orders,
          w: 6,
          title: "Average order",
          aggregate: "avg",
          field: "Amount",
          date: "Placed",
          compare: true,
          filters: [["Status", "ne", "Cancelled"]]
        )
        p.stat(
          @orders,
          w: 6,
          title: "Delivered, not yet paid",
          aggregate: "sum",
          field: "Amount",
          filters: [["Status", "eq", "Delivered"], ["Paid", "ne", "true"]],
          date: :none
        )
        p.row
        p.table(
          @orders,
          w: 16,
          h: 12,
          title: "Orders",
          columns: [
            "Number",
            "Client",
            "Placed",
            "Channel",
            "Status",
            "Deliver on",
            "Days to deliver",
            "Amount",
            "Paid",
            "Invoice"
          ],
          per: 10,
          create: false,
          edit: true,
          delete: false,
          search: true,
          date: "Placed"
        )
        p.form(
          @orders,
          w: 8,
          h: 12,
          title: "New order",
          columns: [
            "Number",
            "Client",
            "Placed",
            "Channel",
            "Status",
            "Deliver on",
            "Delivery window from",
            "Amount",
            "Notes"
          ],
          submit: "Place order",
          success: "Order placed. Add its lines in the table below."
        )
        p.row
        p.table(
          @lines,
          w: 12,
          h: 10,
          title: "Order lines",
          columns: ["Item", "Product", "Quantity, kg", "Unit price per kg", "Line total"],
          per: 8,
          create: true,
          edit: true,
          delete: true,
          search: true,
          date: :none
        )
        p.chart(
          @orders,
          w: 12,
          h: 10,
          title: "Revenue by client and channel",
          chart: "bar",
          group: "Client",
          series: "Channel",
          aggregate: "sum",
          field: "Amount",
          limit: 6,
          date: "Placed",
          filters: [["Status", "ne", "Cancelled"]]
        )
        p.row
        p.table(
          @clients,
          w: 16,
          h: 11,
          title: "Clients",
          columns: [
            "Name",
            "Type",
            "Contact",
            "Phone",
            "Email",
            "Account manager",
            "Discount",
            "Rating",
            "Active",
            "Map",
            "Contract"
          ],
          per: 8,
          create: true,
          edit: true,
          delete: false,
          search: true,
          date: :none
        )
        p.form(
          @clients,
          w: 8,
          h: 11,
          title: "New client",
          columns: [
            "Name",
            "Type",
            "Contact",
            "Email",
            "Phone",
            "Address",
            "Neighborhood",
            "Since",
            "Account manager",
            "Payment terms, days",
            "Discount",
            "Brand color",
            "Contract"
          ],
          submit: "Add client",
          success: "Client added"
        )
        p.row
        p.table(
          @products,
          w: 24,
          h: 9,
          title: "Price list",
          columns: [
            "Name",
            "Kind",
            "Lot",
            "Bag size, g",
            "Retail price",
            "Wholesale price",
            "Margin per bag",
            "Roast level",
            "Tasting notes",
            "Label",
            "Shop page",
            "Active"
          ],
          per: 10,
          create: false,
          edit: false,
          delete: false,
          search: false,
          date: :none
        )
      end

      page("Team & gear", slug: "team") do |p|
        p.table(
          @team,
          w: 16,
          h: 10,
          title: "Team",
          columns: ["Name", "Role", "Email", "Phone", "Started", "Certifications", "Active"],
          per: 9,
          create: false,
          edit: false,
          delete: false,
          search: false
        )
        p.stat(@team, w: 8, h: 5, title: "On the team", filters: [["Active", "eq", "true"]])
        p.stat(
          @equipment,
          w: 8,
          h: 5,
          x: 16,
          y: 5,
          title: "Needs service",
          filters: [["Status", "eq", "Needs service"]]
        )
        p.row
        p.table(
          @equipment,
          w: 16,
          h: 10,
          title: "Equipment",
          columns: [
            "Name",
            "Category",
            "Maker",
            "Purchased",
            "Price",
            "Monthly depreciation",
            "Last service",
            "Next service",
            "Status",
            "Manual",
            "Photo"
          ],
          per: 8,
          create: true,
          edit: true,
          delete: false,
          search: false
        )
        p.image(w: 8, h: 10, title: "Probat drum face", url: PHOTOS[:detail], fit: "cover")
        p.row
        p.stat(@team, w: 8, h: 4, title: "Joined this year", filters: [["Started", "within", "year"]], frame: "plain")
        p.stat(
          @team,
          w: 8,
          h: 4,
          title: "Q Graders",
          filters: [["Certifications", "contains", "Q Grader"]],
          frame: "plain"
        )
        p.stat(
          @equipment,
          w: 8,
          h: 4,
          title: "Gear without a manual on file",
          filters: [["Manual", "empty", ""]],
          frame: "plain"
        )
      end

      page("Sales dashboard", slug: "sales", visibility: "managers", period: "month") do |p|
        p.stat(
          @orders,
          w: 6,
          title: "Revenue",
          aggregate: "sum",
          field: "Amount",
          date: "Placed",
          compare: true,
          filters: [["Status", "ne", "Cancelled"]]
        )
        p.stat(@orders, w: 6, title: "Orders", date: "Placed", compare: true, filters: [["Status", "ne", "Cancelled"]])
        p.stat(
          @orders,
          w: 6,
          title: "Average order",
          aggregate: "avg",
          field: "Amount",
          date: "Placed",
          compare: true,
          filters: [["Status", "ne", "Cancelled"]]
        )
        p.stat(@orders, w: 6, title: "Orders I entered", mine: true, date: "Placed", compare: true)
        p.row
        p.chart(
          @orders,
          w: 12,
          h: 10,
          title: "Revenue by month, whole year",
          chart: "line",
          group: "Placed",
          bucket: "month",
          aggregate: "sum",
          field: "Amount",
          limit: 12,
          date: :none,
          filters: [["Status", "ne", "Cancelled"]]
        )
        p.chart(@orders, w: 6, h: 10, title: "Orders by status", chart: "pie", group: "Status", date: "Placed")
        p.chart(
          @orders,
          w: 6,
          h: 10,
          title: "Revenue by channel",
          chart: "pie",
          group: "Channel",
          aggregate: "sum",
          field: "Amount",
          date: "Placed"
        )
        p.row
        p.pivot(
          @orders,
          w: 12,
          h: 11,
          title: "Revenue by client and month",
          rows: "Client",
          cols: "Placed",
          bucket: "month",
          aggregate: "sum",
          field: "Amount",
          limit: 12,
          date: :none,
          filters: [["Status", "ne", "Cancelled"]]
        )
        p.pivot(
          @lines,
          w: 12,
          h: 11,
          title: "kg by product and month",
          rows: "Product",
          cols: :added,
          bucket: "month",
          aggregate: "sum",
          field: "Quantity, kg",
          limit: 10,
          date: :none
        )
        p.row
        p.people(@orders, w: 8, h: 9, title: "Who enters orders", action: "create")
        p.timeline(@orders, w: 16, h: 9, title: "Order entries per day")
        p.row
        p.latest(@orders, w: 8, h: 10, title: "Latest order changes", action: "update", limit: 10)
        p.table(
          @orders,
          w: 16,
          h: 10,
          title: "Largest orders",
          columns: ["Number", "Client", "Placed", "Channel", "Status", "Amount", "Paid"],
          sort: "Amount",
          dir: "desc",
          per: 8,
          create: false,
          edit: false,
          delete: false,
          search: false,
          date: "Placed"
        )
      end

      page("Quality dashboard", slug: "quality", visibility: "managers", period: "quarter") do |p|
        p.stat(@roasts, w: 6, title: "Roasts", date: "Roasted on", compare: true)
        p.stat(
          @roasts,
          w: 6,
          title: "Average QC score",
          aggregate: "avg",
          field: "QC score",
          date: "Roasted on",
          compare: true
        )
        p.stat(
          @roasts,
          w: 6,
          title: "Failed QC",
          filters: [["Passed QC", "eq", "false"]],
          date: "Roasted on",
          compare: true
        )
        p.stat(
          @lots,
          w: 6,
          title: "Cupping score of arrivals",
          aggregate: "avg",
          field: "Cupping score",
          date: "Arrived",
          compare: true
        )
        p.row
        p.chart(
          @roasts,
          w: 12,
          h: 10,
          title: "QC score by roaster",
          chart: "bar",
          group: "Roasted by",
          aggregate: "avg",
          field: "QC score",
          date: "Roasted on"
        )
        p.chart(
          @roasts,
          w: 12,
          h: 10,
          title: "Roasts per day",
          chart: "line",
          group: "Roasted on",
          bucket: "day",
          limit: 45,
          date: "Roasted on"
        )
        p.row
        p.pivot(
          @roasts,
          w: 12,
          h: 11,
          title: "Lots by roast level",
          rows: "Lot",
          cols: "Roast level",
          limit: 10,
          date: "Roasted on"
        )
        p.chart(
          @roasts,
          w: 12,
          h: 11,
          title: "Drop temperature by level",
          chart: "bar",
          group: "Roast level",
          aggregate: "avg",
          field: "Drop temperature, °C",
          date: "Roasted on"
        )
        p.row
        p.table(
          @roasts,
          w: 16,
          h: 10,
          title: "Failed QC",
          columns: [
            "Batch",
            "Lot",
            "Roasted on",
            "Roasted by",
            "Roast level",
            "Drop temperature, °C",
            "Duration, min",
            "QC score",
            "Notes"
          ],
          filters: [["Passed QC", "eq", "false"]],
          per: 8,
          create: false,
          edit: true,
          delete: false,
          search: false,
          date: "Roasted on"
        )
        p.people(@roasts, w: 8, h: 10, title: "Roasts logged by", action: "create")
      end

      page("Handbook", slug: "handbook", in_menu: false) do |p|
        p.text(
          w: 12,
          h: 9,
          title: "Roast levels",
          body: "Light: drop at 196–201 °C, 10–20 seconds after first crack. Bright acidity, floral and fruit notes, for filter.\nMedium-light: 201–205 °C, 45–60 seconds after first crack. Balanced sweetness, our default for single origins.\nMedium: 205–210 °C, 75–90 seconds. Caramel and chocolate, works for filter and espresso.\nMedium-dark: 210–215 °C, at the edge of second crack. Heavy body, low acidity, the espresso blends.\nDark: 215 °C and beyond, into second crack. Only on request."
        )
        p.image(
          w: 12,
          h: 9,
          title: "Roast color scale",
          fit: "contain",
          upload: [
            "roast-color-scale.png",
            Assets.legend(
              [
                ["Light · 196 °C", "#c8a27a"],
                ["Medium-light · 203 °C", "#a9784f"],
                ["Medium · 208 °C", "#7a4b2a"],
                ["Medium-dark · 213 °C", "#4e2c17"],
                ["Dark · 218 °C", "#2b1710"]
              ]
            )
          ]
        )
        p.row
        p.text(
          w: 8,
          h: 8,
          title: "Cupping protocol",
          body: "8.25 g per 150 ml, water at 93 °C, grind slightly coarser than filter. Break the crust at 4 minutes, skim, taste from 8 to 20 minutes as the cups cool. Score fragrance, flavor, aftertaste, acidity, body, balance and overall on the SCA form. Anything under 84 does not go on the shelf as a single origin."
        )
        p.text(
          w: 8,
          h: 8,
          title: "Delivery routine",
          body: "Pack the evening before: bags labeled with the roast date, invoice in the box, door codes on the run sheet. The van leaves at 7:30, cafés first, offices after 9:00. Mark the order Delivered at the door and take a photo of the drop if nobody signs."
        )
        p.text(
          w: 8,
          h: 8,
          title: "Green storage",
          body: "Keep green coffee at 15–22 °C and under 60 % humidity, off the floor and away from the roaster. Count stock on the first working day of the month and update Remaining, kg on every lot. Anything older than 12 months goes to the blend or to cold brew."
        )
        p.row
        p.link(w: 6, h: 3, title: "Back to Today", page: "home")
        p.link(w: 6, h: 3, title: "SCA protocols", href: "https://sca.coffee/research/protocols-best-practices")
        p.image(w: 12, h: 8, title: "A roastery in Eugene, Oregon", url: PHOTOS[:oregon], fit: "cover")
      end
    end
  end
end
