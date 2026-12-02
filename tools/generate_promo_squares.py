"""앱 소개용 정사각형 이미지 4장(1080x1080)을 한국어·영어로 만든다.

스토어 스크린샷(release/store_screenshots/ko, en)을 휴대폰 틀에 넣고 위에 소개 문구를 얹는다.

    python3 tools/generate_promo_squares.py   (결과: release/promo_square/ko, en)
"""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
FONT = ROOT + '/tools/fonts/Jua-Regular.full.ttf'
S = 1080
K = 2  # 2배로 그린 뒤 줄인다
W = S * K

INK = (75, 66, 99)
SOFT = (125, 116, 150)
WHITE = (255, 255, 255)
PINK = (247, 127, 171)
SKY = (109, 181, 242)
MINT = (95, 204, 171)
BUTTER = (247, 201, 72)
LAV = (154, 135, 242)

SLIDES = {
    'ko': [
        ('01_title', '밀고, 돌리고, 대칭 완성!', '타일을 바꾸고 보드를 돌려 대칭을 만들어요', PINK),
        ('02_rush', '60초 러시', '콤보를 쌓고 피버 타임에 점수 2배!', SKY),
        ('03_stage_select', '300탄 스테이지', '5x5, 7x7, 9x9 판마다 100탄씩', MINT),
        ('06_tutorial_yx', '수학 속 대칭이동을 게임으로', 'y = x, 점대칭까지 직접 해 보며 익혀요', LAV),
    ],
    'en': [
        ('01_title', 'Swap, rotate, make it symmetric!', 'Swap tiles and rotate the board to match', PINK),
        ('02_rush', '60-Second Rush', 'Build combos and score double in Fever Time!', SKY),
        ('03_stage_select', '300 Stages', '100 stages each on 5x5, 7x7 and 9x9', MINT),
        ('06_tutorial_yx', 'Learn reflections by playing', 'Try y = x, point symmetry and more', LAV),
    ],
}


def font(px):
    return ImageFont.truetype(FONT, int(px * K))


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def background(accent):
    img = Image.new('RGB', (W, W))
    d = ImageDraw.Draw(img)
    for y in range(W):
        d.line([(0, y), (W, y)], fill=lerp((255, 248, 241), (241, 238, 255), y / W))
    blobs = Image.new('RGBA', (W, W), (0, 0, 0, 0))
    bd = ImageDraw.Draw(blobs)
    for x, y, r, c in [
        (130, 140, 300, lerp(accent, WHITE, 0.45) + (120,)),
        (960, 260, 280, (189, 224, 255, 110)),
        (160, 900, 300, (174, 235, 216, 100)),
        (940, 960, 300, (255, 235, 166, 110)),
        (540, 620, 260, (255, 194, 217, 70)),
    ]:
        bd.ellipse(((x - r) * K, (y - r) * K, (x + r) * K, (y + r) * K), fill=c)
    blobs = blobs.filter(ImageFilter.GaussianBlur(90 * K))
    img.paste(blobs, (0, 0), blobs)
    return img.convert('RGBA')


def shadow(size, box, radius, color, blur, offset=(0, 0), alpha=90):
    layer = Image.new('RGBA', size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle(
        (box[0] + offset[0], box[1] + offset[1], box[2] + offset[0], box[3] + offset[1]), radius, fill=color + (alpha,))
    return layer.filter(ImageFilter.GaussianBlur(blur))


def centered(d, cy, text, f, fill):
    bb = d.textbbox((0, 0), text, font=f)
    d.text((W / 2 - (bb[0] + bb[2]) / 2, cy - (bb[1] + bb[3]) / 2), text, font=f, fill=fill)


def fit_font(d, text, px, max_w):
    while px > 30:
        f = font(px)
        bb = d.textbbox((0, 0), text, font=f)
        if bb[2] - bb[0] <= max_w:
            return f
        px -= 2
    return font(px)


def phone(img, shot, cx, top, width):
    """스크린샷을 둥근 흰 휴대폰 틀에 넣는다."""
    bezel = 16 * K
    sw = width - bezel * 2
    sh = int(sw * shot.height / shot.width)
    h = sh + bezel * 2
    x0, y0 = int(cx - width / 2), int(top)
    box = (x0, y0, x0 + width, y0 + h)
    r = 62 * K
    img.alpha_composite(shadow(img.size, box, r, (120, 100, 160), 36 * K, (0, 22 * K), 80))
    layer = Image.new('RGBA', img.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle(box, r, fill=WHITE, outline=(233, 228, 246), width=2 * K)
    img.alpha_composite(layer)
    screen = shot.convert('RGB').resize((sw, sh), Image.LANCZOS)
    mask = Image.new('L', (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, sw - 1, sh - 1), r - bezel, fill=255)
    img.paste(screen, (x0 + bezel, y0 + bezel), mask)


def make(lang, idx, shot_name, title, sub, accent):
    img = background(accent)
    d = ImageDraw.Draw(img)
    # 위: 앱 이름 알약 → 제목 → 부제
    name = 'Symmetry Rush'
    fn = font(26)
    bb = d.textbbox((0, 0), name, font=fn)
    pw, ph = bb[2] - bb[0] + 48 * K, 52 * K
    box = (int(W / 2 - pw / 2), 54 * K, int(W / 2 + pw / 2), 54 * K + ph)
    layer = Image.new('RGBA', img.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle(box, ph // 2, fill=lerp(accent, WHITE, 0.72) + (255,), outline=WHITE, width=3 * K)
    img.alpha_composite(layer)
    d = ImageDraw.Draw(img)
    centered(d, (box[1] + box[3]) / 2, name, fn, lerp(accent, INK, 0.55))
    centered(d, 172 * K, title, fit_font(d, title, 74, W - 120 * K), INK)
    centered(d, 244 * K, sub, fit_font(d, sub, 36, W - 140 * K), SOFT)
    # 아래: 휴대폰 (아래쪽은 화면 밖으로 살짝 잘린다)
    shot = Image.open(f'{ROOT}/release/store_screenshots/{lang}/{shot_name}.png')
    phone(img, shot, W / 2, 300 * K, 470 * K)
    out = img.convert('RGB').resize((S, S), Image.LANCZOS)
    folder = f'{ROOT}/release/promo_square/{lang}'
    os.makedirs(folder, exist_ok=True)
    path = f'{folder}/{idx:02d}_{shot_name.split("_", 1)[1]}.png'
    out.save(path, optimize=True)
    print(path)


for lang, slides in SLIDES.items():
    for i, s in enumerate(slides, 1):
        make(lang, i, *s)
