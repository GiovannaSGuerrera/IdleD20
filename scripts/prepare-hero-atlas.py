"""Normalize a transparent 4 x 7 concept sheet to the runtime atlas."""
import argparse

from PIL import Image

parser = argparse.ArgumentParser()
parser.add_argument("source")
parser.add_argument("output")
parser.add_argument("--enemies", action="store_true")
args = parser.parse_args()

source = Image.open(args.source).convert("RGBA")
mask = source.getchannel("A").point(lambda value: 255 if value >= 48 else 0)
source.putalpha(source.getchannel("A").point(lambda value: value if value >= 48 else 0))


def cuts(projection, cells):
    length = len(projection)
    result = [0]
    for index in range(1, cells):
        center = index * length / cells
        margin = length / cells * 0.18
        result.append(min(range(round(center - margin), round(center + margin) + 1),
                          key=lambda point: (projection[point], abs(point - center))))
    return result + [length]


rows = cuts([sum(mask.crop((0, y, source.width, y + 1)).get_flattened_data()) for y in range(source.height)], 5 if args.enemies else 7)
frames = []
for top, bottom in zip(rows, rows[1:]):
    row_mask = mask.crop((0, top, source.width, bottom))
    cols = cuts([sum(row_mask.crop((x, 0, x + 1, row_mask.height)).get_flattened_data())
                 for x in range(source.width)], 4)
    for left, right in zip(cols, cols[1:]):
        frame = source.crop((left, top, right, bottom))
        box = mask.crop((left, top, right, bottom)).getbbox()
        if box is None:
            raise ValueError("Missing frame at cell " + str(len(frames)))
        frames.append(frame.crop(box))

idle_height = sorted(frame.height for frame in frames[:4])[2]
scale = min(90 / idle_height, 126 / max(frame.width for frame in frames),
            123 / max(frame.height for frame in frames))
atlas = Image.new("RGBA", (512, (len(rows) - 1) * 128))
for index, frame in enumerate(frames):
    if args.enemies:
        row_frames = frames[index // 4 * 4:index // 4 * 4 + 4]
        target = [86, 96, 96, 78, 112][index // 4]
        scale = min(target / row_frames[0].height, 126 / max(f.width for f in row_frames),
                    123 / max(f.height for f in row_frames))
    frame = frame.resize((max(1, round(frame.width * scale)), max(1, round(frame.height * scale))),
                         Image.Resampling.NEAREST)
    col, row = index % 4, index // 4
    atlas.paste(frame, (col * 128 + (128 - frame.width) // 2, row * 128 + 124 - frame.height))
atlas.save(args.output)
print(f"rows={rows} idle_height={idle_height * scale:.1f}px frames={len(frames)}")
