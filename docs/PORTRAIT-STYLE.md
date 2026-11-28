# Визуальный код Winter Vacancy · портреты

## Композиция

Герой находится слева и смотрит вправо. Собеседница занимает правую половину и поворачивается к нему в три четверти. Ближний и дальний глаза отличаются по ширине, линия плеч асимметрична. Проверять направление на силуэте тела с выключенным лицом. Цвет волос игрока — светлая пшеница, тень медовая, одежда синяя и кремовая. Расстановку проверять на настоящем игровом кадре 960 × 540.

## Портретный ассет

В каталоге каждой героини лежат body.png, neutral.png и smile.png. Все три — RGBA 260 × 460. Локальный ноль совпадает с верхним левым углом холста. Body содержит волосы, кожу, одежду, руки и силуэт головы с пустым лицом. В изображениях эмоций непрозрачна только область мимики. Комнатная фигура хранится отдельно в room.png. Гостиная использует отдельный трёхкадровый спрайт для малого плана.

Для новой эмоции открыть копию холста поверх body, сохранить координаты глаз и челюсти, рисовать только на слое лица. Экспортировать прозрачный холст целиком. Добавить имя слоя в загрузчик и привязать к реплике. У одежды и причёски остаётся один источник на все эмоции.

## Пиксель и движение

Для правки арта использовать несколько крупных тоновых пятен на материал. Для хозяйки и героя финальную текстуру получают одним уменьшением мастер-арта с сохранением полупрозрачности контура. На остальных стойках используется палитра до 56 цветов. Повторное увеличение промежуточного спрайта даёт рваные края на волосах и кистях. На узле крупного портрета включена фильтрация nearest. UI рендерится отдельно для читаемости кириллицы.

В гостиной один счётчик задаёт смещение 0, 1, 2, 1 исходных пикселей с шагом 0,5 с. В текущей пробе вестибюля и котельной крупный портрет выводится в нейтральной фазе. Смена neutral/smile оставляет контуры волос, свитера и кистей на месте. Следующий вариант движения требует отдельной проверки локального смещения в игровом кадре.

[Рендерер портрета](../game/scripts/standing.gd) · [Ассеты героинь](../game/assets/standing) · [Сцена гостиной](../game/scripts/lounge.gd)

## Малые фигуры в вестибюле

[Атлас стоек](../game/assets/lobby/world-actors-v2.png) создан встроенным ImageGen по оригинальным дизайнам Winter Vacancy. В верхнем ряду хозяйка, в нижнем Каэдэ. Слева первая фаза, справа вторая. Исходный лист RGBA 1254 × 1254 px. Для каждой пары вырезы сдвинуты ровно на 575 px по X. Подошвы имеют общий диапазон по X после компенсации сдвига и общую нижнюю границу по Y.

| Персонаж | Два выреза x, y, ширина, высота | Размер на экране | Опора от левого верхнего угла |
| --- | --- | --- | --- |
| Хозяйка | (248, 52, 178, 547), (823, 52, 178, 547) | 43 × 132 | (19, 132) |
| Каэдэ | (214, 653, 227, 567), (789, 653, 227, 567) | 54 × 136 | (27, 136) |

Референсами дизайна служили `Owner/body.png` и `Kaede/body.png` из `game/assets/standing`.

<details>
<summary>Промпт ImageGen</summary>

Use case: game-asset sprite sheet for an original 2D winter inn game. Create a truly transparent RGBA square PNG arranged as a 2-column × 2-row atlas. Top row: adult auburn-haired innkeeper from reference 1, two neighboring sixty-frame idle poses. Bottom row: adult honey-blonde mechanic Kaede from reference 2, two neighboring idle poses. References are original Winter Vacancy costume and hair designs for identity. Draw NEW full-body small room sprites from these designs, including finished tiny readable facial features. The innkeeper has a low auburn ponytail, teal Nordic-pattern winter turtleneck, indigo pleated skirt, dark brown tights and sturdy short indoor boots. Kaede has a honey-blonde wavy high ponytail with dark-green scrunchie, dark forest-green knit sweater with cream sleeve stripes and tiny snowflake at breast, charcoal pleated skirt, opaque dark tights, brown indoor boots, and one hand lightly resting on her hip. Keep figures fully dressed. Both stand in three-quarter view facing gently toward viewer-left, with natural weight on one leg, clear other shoe at a slightly different x, adult proportions using four to four-and-a-half head heights. Keep the characters' visible widths around 31–35% of their heights, like small figures in a retro isometric narrative game. Slightly elevated camera, readable eyes with bold warm dark pixels, compact shadow shapes, bold dark colored outline, 2–3 clustered shade levels per material. True deliberate chunky 16-bit pixel-art clusters that read at 38 pixels wide by 120 pixels high, sharp steps and clean silhouette. Flat original pixel art, no glossy soft highlights or noise, avoid oversized bobble heads, long stiletto limbs, doll-like side profile, pasted eyes or thin busy texture. Use a regular 2×2 grid with equal 512×512 cells if possible and equal scale in all cells. Place each sprite centered in its cell, at least 60 px from all cell boundaries, about 380 px tall, with boots entirely visible. Left pose neutral, right pose inhaling subtly with upper body shifting by 1–2 small design pixels and the mouth transitioning subtly, keep shoes and their stance in precisely the same location. Everything outside the four characters is alpha-transparent; no checkerboard, no background, no ground shadows, no labels, no graphics, no frame or text.

</details>
