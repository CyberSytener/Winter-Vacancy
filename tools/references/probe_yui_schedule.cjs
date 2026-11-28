// Run the selected RU 1.08 event pages on their interpreter with synthetic state.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");

const www = process.argv[2];
if (!www) {
    console.error("Usage: node tools/references/probe_yui_schedule.cjs <local RU 1.08 www>");
    process.exit(2);
}

const read = file => fs.readFileSync(path.join(www, file), "utf8").replace(/^\uFEFF/, "");
const ctx = vm.createContext({
    assert, Graphics: { frameCount: 0 }, BattleManager: {}, DataManager: {},
    SceneManager: { isSceneChanging: () => false, _scene: { _windowLayer: { children: [] } } },
    Scene_Map: class {}, Sprite: class {}, Window_Base: class {},
    Spriteset_Base: class {}, Spriteset_Map: class {},
    AudioManager: { playSe() {}, fadeOutBgs() {} },
    ImageManager: { isObjectCharacter: () => false, isZeroParallax: name => name.startsWith("!") },
    system: read("data/System.json"),
    commonEvents: read("data/CommonEvents.json"),
    map010: read("data/Map010.json"),
});
const run = (code, filename) => vm.runInContext(code, ctx, { timeout: 5000, filename });
run(read("js/rpg_core.js").split("function Utils()")[0], "rpg_core.js:helpers");
run(read("js/rpg_objects.js"), "rpg_objects.js");
run(read("js/plugins.js"), "plugins.js");
run('const PluginManager = { parameters: name => $plugins.find(p => p.name === name).parameters };',
    "plugin-parameters");
run(read("js/plugins/Chronus.js"), "Chronus.js");

const report = run(String.raw`
const $dataCommonEvents = JSON.parse(commonEvents);
const $dataSystem = JSON.parse(system);
const $dataMap = JSON.parse(map010);
$dataMap.meta = {};
const $dataItems = [];
const $gameParty = { inBattle: () => false, hasItem: () => false };
const $gameMessage = { isBusy: () => false };
let hasNightSkill = false;
const $gameActors = { actor: () => ({
    isStateAffected: () => false,
    hasSkill: id => id === 59 && hasNightSkill,
}) };
let $gameMap, $gameVariables, $gameSwitches, $gameScreen, $gameSystem;
let rolls;
const calls = [];
const setupChild = Game_Interpreter.prototype.setupChild;
Game_Interpreter.prototype.setupChild = function(list, id) {
    calls.push($dataCommonEvents.findIndex(event => event && event.list === list));
    setupChild.call(this, list, id);
};
// Capture the requested asset in the normal picture slot, with no renderer.
Game_Interpreter.prototype.PlayRenAnime = function(slot, name, count, ticks, type, x, y, alpha, sx, sy) {
    $gameScreen.showPicture(slot, name, 0, x, y, sx, sy, alpha, 0);
};
Math.randomInt = max => {
    const result = (rolls.shift() ?? 1) - 1;
    assert(result >= 0 && result < max, "Fixed draw outside the source range");
    return result;
};

function reset(hour, minute, room, period) {
    $gameMap = new Game_Map();
    $gameMap._mapId = 10;
    $gameVariables = new Game_Variables();
    $gameSwitches = new Game_Switches();
    $gameScreen = new Game_Screen();
    $gameSystem = new Game_System();
    rolls = [];
    calls.length = 0;
    hasNightSkill = false;
    const clock = $gameSystem.chronus();
    clock._disableTint = true;
    clock._disableWeather = true;
    clock.setTime(hour, minute);
    for (const [id, value] of [[41,room], [136,1], [137,2], [138,2], [139,4], [140,18],
                              [158,period], [418,hour], [591,1], [801,3]]) {
        $gameVariables.setValue(id, value);
    }
    $gameSwitches.setValue(174, true);
    return clock;
}

function execute(list) {
    const interpreter = new Game_Interpreter();
    interpreter.setup(list, 0);
    for (let tick = 0; interpreter.isRunning() && tick < 1000; tick++) {
        Graphics.frameCount++;
        interpreter.update();
    }
    assert(!interpreter.isRunning(), "Event did not finish");
}

function pageIndex(id) {
    return Game_Event.prototype.findProperPageIndex.call({
        event: () => $dataMap.events[id],
        meetsConditions: Game_Event.prototype.meetsConditions,
    });
}

function updatePage(id) {
    assert.equal(pageIndex(id), 0, "Expected active page 0 of Map010 event " + id);
    execute($dataMap.events[id].pages[0].list);
}

const value = id => $gameVariables.value(id);
const flag = id => $gameSwitches.value(id);
const snapshots = [];
function record(test) {
    snapshots.push({
        test,
        time: [value(239), value(240)].map(n => String(n).padStart(2, "0")).join(":"),
        chronus_day: $gameSystem.chronus().getTotalDay(),
        story_day: [value(136), value(137), "/", value(138), value(139)].join(""),
        days_left: value(140), processed_hour: value(418), period: value(158),
        room: value(62), slot: value(63), relocation_pending: flag(1160),
        room_selected: flag(1261), selected_npcs: value(1312), publish_page: pageIndex(49),
        tatami_occupancy: value(110),
        picture: $gameScreen.picture(value(63))?.name() ?? null,
        hourly_resets: calls.filter(id => id === 19).length,
        capacity_checks: calls.filter(id => id === 907).length,
    });
}

function chooseRoom(expectedRoom) {
    updatePage(153);
    assert.equal(value(62), expectedRoom);
    assert.equal(value(63), 0);
    assert(flag(1261) && flag(1160));
    assert.equal(value(1312), 1);
    assert.equal(pageIndex(153), 1);
}

function settle(expectedRoom, expectedSlot, expectedPicture) {
    chooseRoom(expectedRoom);
    assert.equal(pageIndex(49), -1);
    // Supply the other ten decisions; their schedules are outside this probe.
    $gameVariables.setValue(1312, 11);
    updatePage(49);
    assert.equal(value(63), expectedSlot);
    assert.equal($gameScreen.picture(expectedSlot)?.name(), expectedPicture);
    assert(!flag(1160));
}

let clock = reset(10, 58, 1, 1);
clock.addTime(1);
updatePage(29);
assert(!calls.includes(19) && !flag(1160));
record("minute_without_hour_change");

clock.addTime(1);
updatePage(29);
assert.equal(value(418), 11);
assert(flag(1160) && !flag(1261));
record("hour_reset");
chooseRoom(1);
assert.equal(pageIndex(49), 2, "Opening day masks the common finalizer");
record("opening_day_room");
updatePage(29);
assert.equal(calls.filter(id => id === 19).length, 1);
assert.equal(value(62), 1);
record("same_hour_repeated");

for (const full of [false, true]) {
    clock = reset(10, 59, 13, 1);
    execute($dataCommonEvents[321].list);
    assert.equal(value(139), 5);
    assert.equal(value(140), 17);
    assert.equal(clock.getTotalDay(), 2);
    clock.addTime(1);
    updatePage(29);
    // Fill the room after CE 19 has cleared the shared capacity counters.
    $gameVariables.setValue(110, full ? 4 : 0);
    rolls = full ? [13, 6] : [13];
    if (full) {
        settle(6, 20, undefined);
        assert.equal(value(110), 4);
    } else {
        settle(13, 20, "pictures/MAP1/D_1_JapaneseStyleRoom_UpperLeftTall1_0000");
        assert.equal(value(110), 1);
    }
    assert.equal(calls.filter(id => id === 907).length, full ? 2 : 1);
    record(full ? "full_tatami_rerolls" : "next_story_day_tatami");
}

for (const [replay, nightSkill, label] of [
    [false, false, "midnight_default"],
    [false, true, "midnight_skill_only"],
    [true, false, "midnight_replay_only"],
    [true, true, "midnight_replay_and_skill"],
]) {
    clock = reset(23, 59, 8, 4);
    $gameVariables.setValue(140, 17);
    $gameVariables.setValue(139, 5);
    $gameSwitches.setValue(338, replay);
    hasNightSkill = nightSkill;
    clock.addTime(1);
    assert.equal(clock.getTotalDay(), 2);
    updatePage(29);
    assert.equal(value(140), 17);
    if (replay && nightSkill) {
        assert.equal(clock.getTotalDay(), 3);
        assert.equal(value(158), 5);
        settle(8, 21, "pictures/MAP1/D_1_Yuiroom_YuiEnd_0000");
    } else {
        assert.equal(clock.getTotalDay(), 2);
        assert(!flag(1160) && !calls.includes(19));
    }
    record(label);
}
snapshots;
`, "schedule-scenarios");

for (const entry of report) {
    if (entry.picture) {
        assert(fs.existsSync(path.join(www, "img", entry.picture + ".rpgmvp")), entry.picture);
    }
}
console.log(JSON.stringify(report, null, 2));
