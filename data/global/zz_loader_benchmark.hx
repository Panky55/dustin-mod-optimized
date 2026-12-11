import Sys;
import haxe.Timer;

var benchmarkSong = Sys.getEnv("DUSTIN_LOAD_BENCH");
var benchmarkState = null;
var benchmarkPhase = 0;
var benchmarkWait = 0.;
var benchmarkRequest = 0.;
var benchmarkBegin = 0.;
var benchmarkRendered = false;

function benchmarkPreCreate(state) {
    if (state == benchmarkState) benchmarkBegin = Timer.stamp();
}
function benchmarkPostSwitch() {
    if (benchmarkState != null && FlxG.state == benchmarkState) {
        var ready = Timer.stamp();
        Sys.println("[LOAD_BENCH] " + benchmarkSong + " create=" + (ready - benchmarkBegin)
            + " request=" + (ready - benchmarkRequest));
        benchmarkPhase = 2;
        benchmarkWait = 0.;
    }
}
function benchmarkUpdate() {
    benchmarkWait += FlxG.elapsed;
    if (benchmarkPhase == 0 && benchmarkWait > .5) {
        benchmarkPhase = 1;
        benchmarkRequest = Timer.stamp();
        PlayState.loadSong(benchmarkSong, "hard");
        benchmarkState = new PlayState();
        FlxG.switchState(benchmarkState);
    } else if (benchmarkPhase == 2 && benchmarkWait > .5) {
        Sys.exit(0);
    }
}
function benchmarkRender(context) {
    if (benchmarkPhase == 2 && !benchmarkRendered) {
        benchmarkRendered = true;
        Sys.println("[LOAD_BENCH] " + benchmarkSong + " firstRender=" + (Timer.stamp() - benchmarkBegin));
    }
}
if (benchmarkSong != null) {
    FlxG.autoPause = false;
    Options.autoPause = false;
    FlxG.signals.preStateCreate.add(benchmarkPreCreate);
    FlxG.signals.postStateSwitch.add(benchmarkPostSwitch);
    FlxG.signals.preUpdate.add(benchmarkUpdate);
    window.onRender.add(benchmarkRender, false, -100);
}
