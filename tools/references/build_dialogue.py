"""Build the offline RU 1.08 dialogue reference from www and the existing local screenshot library."""
import argparse
import json
from html import escape
from pathlib import Path


def build(source, library):
    events = json.loads((source / "data/CommonEvents.json").read_text("utf-8-sig"))
    scene = json.loads((source / "data/Map010.json").read_text("utf-8-sig"))
    section = library / "10-dialog-windows"
    for filename in ("room.png", "talk.png"):
        if not (library / "06-yui-tatami" / filename).is_file():
            raise FileNotFoundError(filename)
    section.mkdir(exist_ok=True)
    groups = [
        ("Приветствие Юи", 76, [166, 168, 169, 170, 171, 172, 173]),
        ("Задачи и вызов меню", 76, [219, 220]),
        ("Вопрос героя и четыре действия", 110, list(range(47, 54))),
        ("Закрытие окон и задач", 76, [222, 223, 224, 226]),
    ]
    details = []
    for title, event, indices in groups:
        lines = []
        for index in indices:
            cmd = events[event]["list"][index]
            args = json.dumps(cmd["parameters"], ensure_ascii=False)
            lines.append(f'[{index}] {cmd["code"]}  {escape(args)}')
        details.append(f"<details><summary>{title}</summary><p>www/data/CommonEvents.json [{event}].list</p><pre>"
                       + "\n".join(lines) + "</pre></details>")
    anchors = []
    for index in (6, 7):
        e = scene["events"][index]
        anchors.append(f"№{index} {escape(e['name'])} ({e['x']}, {e['y']})")
    page = """<!doctype html><html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>Татами · окна разговора</title><style>body{max-width:1000px;margin:2rem auto;padding:0 1rem;background:#20252a;color:#f4f0e6;font:17px/1.5 system-ui}a{color:#b8dddb}img{width:100%;image-rendering:pixelated}label,summary{cursor:pointer}label{margin-right:1em}figure{margin:1rem 0}#room:checked~figure .talk,#talk:checked~figure .room{display:none}details{padding:.6em 0;border-bottom:1px solid #58626a}pre{overflow:auto}</style>
<a href="../index.html">К библиотеке</a><h1>Два собеседника в комнате с татами</h1>
<input id="room" name="frame" type="radio"><label for="room">До разговора</label><input id="talk" name="frame" type="radio" checked><label for="talk">Выбор действия</label>
<figure><img class="room" src="../06-yui-tatami/room.png" alt="Комната до разговора"><img class="talk" src="../06-yui-tatami/talk.png" alt="Комната, стойка Юи, две реплики и меню"></figure>
<p>В кадре одновременно видны приветствие Юи, вопрос героя и список действий. Для приветствия сценарий выбирает окно 2 и запрещает ему закрываться. Затем окно 1 показывает вопрос героя. Следующая команда 102 задаёт варианты ответа.</p>
<h2>Привязка к карте</h2><p>В www/data/Map010.json заданы исходные позиции событий в клетках: ANCHORS. В приветствии MWP_VALID 7 2 1 означает «событие 7, окно 2, сверху». У героя команда 6 1 1 привязывает окно 1 к событию 6.</p>
<p>Разбор аргументов: www/js/plugins/MessageWindowPopup.js, строки 612–631. Запрет закрытия выбранного окна: www/js/plugins/FTKR_ExMessageWindow2.js, строки 747–749. В конце сценарий явно закрывает окна 1, 2 и 4.</p>
<h2>Команды выбранной ветки</h2>DETAILS</html>"""
    (section / "index.html").write_text(page.replace("ANCHORS", ", ".join(anchors)).replace("DETAILS", "".join(details)), "utf8")
    index = library / "index.html"
    contents = index.read_text("utf8")
    if "10-dialog-windows/index.html" not in contents:
        link = '<h2>Диалог на татами</h2><a href="10-dialog-windows/index.html">Окна, привязки и выбор действия</a>'
        index.write_text(contents.replace("</html>", link + "</html>"), "utf8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Winter Memories RU 1.08 www")
    parser.add_argument("library", type=Path)
    args = parser.parse_args()
    build(args.source, args.library)
