from PIL import Image
import sys
source = Image.open(sys.argv[1]).convert("RGBA")
atlas = Image.new("RGBA", (512, 896))
rows = [0, 235, 474, 700, 950, 1185, 1390, 1659]
for row, (top, bottom) in enumerate(zip(rows, rows[1:])):
    xs = {2: [0, 225, 490, 732, 948], 5: [0, 210, 434, 675, 948]}.get(row, [0, 237, 474, 730, 948])
    for col, (left, right) in enumerate(zip(xs, xs[1:])):
        frame = source.crop((left, top, right, bottom))
        box = frame.getchannel("A").point(lambda value: 255 if value >= 48 else 0).getbbox()
        assert box is not None, (row, col)
        frame = frame.crop(box)
        frame = frame.resize((round(frame.width * .45), round(frame.height * .45)), Image.Resampling.NEAREST)
        assert frame.width <= 128 and frame.height <= 124
        atlas.paste(frame, (col * 128 + (128 - frame.width) // 2, row * 128 + 124 - frame.height))
atlas.save("assets/heroes/neria-playtest.png")
