require "vips"
require "erb"

module Demo
  module Assets
    extend self

    PAGE = [520, 736].freeze

    def pdf(title, lines, accent:)
      jpeg = document(title, lines, accent: accent)
      content = "q 595 0 0 842 0 0 cm /Im1 Do Q"
      objects = [
        "<< /Type /Catalog /Pages 2 0 R >>",
        "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] " \
          "/Resources << /XObject << /Im1 4 0 R >> >> /Contents 5 0 R >>",
        "<< /Type /XObject /Subtype /Image /Width #{PAGE.first} /Height #{PAGE.last} /ColorSpace /DeviceRGB " \
          "/BitsPerComponent 8 /Filter /DCTDecode /Length #{jpeg.bytesize} >>\nstream\n"
          .b +
          jpeg +
          "\nendstream".b,
        "<< /Length #{content.bytesize} >>\nstream\n#{content}\nendstream"
      ]
      out = "%PDF-1.4\n".b
      offsets = objects.map.with_index(1) do |body, i|
        offset = out.bytesize
        out << "#{i} 0 obj\n".b << body.b << "\nendobj\n".b
        offset
      end

      xref = out.bytesize
      out << "xref\n0 #{objects.size + 1}\n0000000000 65535 f \n".b
      offsets.each { |offset| out << format("%010d 00000 n \n", offset).b }
      out << "trailer\n<< /Size #{objects.size + 1} /Root 1 0 R >>\nstartxref\n#{xref}\n%%EOF\n".b
    end

    def document(title, lines, accent:)
      width, height = PAGE
      page = blank(width, height, [255, 255, 255]).draw_rect(rgb(accent), 0, 0, width, 12, fill: true)
      markup = "<span size=\"x-large\" weight=\"bold\">#{h(title)}</span>\n\n#{lines.map { |line| h(line) }.join("\n")}"
      write(page, markup, 11, 40, 44, width - 80, "#18181b").write_to_buffer(".jpg", Q: 68)
    end

    def picture(width, height, from, to, caption = nil)
      image = gradient(width, height, from, to)
      if caption
        image = write(image, "<span weight=\"bold\">#{h(caption)}</span>", 15, 24, height - 52, width - 48, "#ffffff")
      end

      image.write_to_buffer(".png")
    end

    def photo(width, height, from, to, caption)
      image = gradient(width, height, from, to)
      image = write(image, "<span weight=\"bold\">#{h(caption)}</span>", 15, 24, height - 52, width - 48, "#ffffff")
      image.write_to_buffer(".jpg", Q: 72)
    end

    def legend(bands, width: 960, height: 220)
      image = blank(width, height, [255, 255, 255])
      slot = width / bands.size
      bands.each_with_index do |(label, hex), i|
        image = image.draw_rect(rgb(hex), i * slot, 0, slot, height - 60, fill: true)
        image = write(image, h(label), 20, (i * slot) + 12, height - 50, slot - 24, "#18181b")
      end

      image.write_to_buffer(".png")
    end

    def csv(rows) = rows.map { |row| row.join(",") }.join("\n") << "\n"

    def shade(hex, factor) = format("#%02x%02x%02x", *rgb(hex).map { |v| (v * factor).round.clamp(0, 255) })

    private

    def blank(width, height, color)
      Vips::Image.black(width, height, bands: 3).add(color).cast(:uchar).copy(interpretation: :srgb)
    end

    def gradient(width, height, from, to)
      a = rgb(from)
      b = rgb(to)
      xyz = Vips::Image.xyz(width, height)
      t = ((xyz[0] / width.to_f) + (xyz[1] / height.to_f)) / 2
      t.linear(b.zip(a).map { |bb, aa| bb - aa }, a).cast(:uchar).copy(interpretation: :srgb)
    end

    def write(image, markup, size, x, y, width, color)
      text = Vips::Image.text(
        "<span foreground=\"#{color}\">#{markup}</span>",
        font: "sans #{size}",
        width: width,
        dpi: 96,
        rgba: true
      )
      image.composite2(text, :over, x: x, y: y).flatten
    rescue Vips::Error
      image
    end

    def rgb(hex) = hex.delete("#").scan(/../).map(&:hex)

    def h(text) = ERB::Util.html_escape(text.to_s).to_str
  end
end
