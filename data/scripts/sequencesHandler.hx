import flixel.animation.FlxAnimationController;

import hxvlc.openfl.Video;

import ExtShakeTween;
import ScriptOrdering;

public var getSequenceTimePosition = () -> return songPos;

final timeFunctions:Array<Array<Dynamic>> = [];
var timeFunctionsNeedUpdate:Bool = false;
var timeFunctionsIndex:Null<Int>;

public function addFunctionAtTime(ms:Float, func:Void->Void) {
	final data = [ms, func];

	if (timeFunctionsIndex == null) timeFunctions.push(data);
	else {
		timeFunctionsNeedUpdate = true;

		for (i in timeFunctionsIndex...timeFunctions.length) {
			if (ms <= timeFunctions[i][0]) {
				timeFunctions.insert(i, data);
				return;
			}
		}
		timeFunctions.push(data);
	}
}

public function sortTimeFunctions() {
	timeFunctions.sort((a:Array<Dynamic>, b:Array<Dynamic>) -> {
		return a[0] > b[0] ? 1 : -1;
	});

	if (timeFunctionsIndex == null) timeFunctionsIndex = 0;
	else {
		timeFunctionsIndex = 0;
		while (timeFunctionsIndex < timeFunctions.length && getSequenceTimePosition() >= timeFunctions[timeFunctionsIndex][0]) timeFunctionsIndex++;
	}
}

final timeTweens:Array<Array<Dynamic>> = [];
final activeTimeTweens:Array<Array<Dynamic>> = [];
var timeTweensNeedUpdate:Bool = false;
var timeTweensIndex:Null<Int>;

public function prepareVarTween(ms:Float, object:Dynamic, startValues:Dynamic, values:Dynamic, ?duration:Float, ?options:Dynamic):FlxTween {
	final tween = FlxTween.tween(object, values, duration, options);

	// VarTween.initializeVars
	for (fieldPath in Reflect.fields(startValues)) {
		var target:Dynamic = object;
		var path = FlxTween.parseFieldString(fieldPath);
		var field = path.pop();
		for (component in path)
		{
			if (Type.typeof(component) == TInt)
			{
				if ((target is Array))
				{
					var index:Int = cast component;
					var arr:Array<Dynamic> = cast target;
					target = arr[index];
				}
			}
			else
			{ // TClass(String)
				target = Reflect.getProperty(target, component);
			}
		}

		for (info in tween._propertyInfos) {
			if (info.object == target && info.field == field) {
				info.startValue = Reflect.getProperty(startValues, fieldPath);
				info.range -= info.startValue;
			}
		}
	}

	tween._secondsSinceStart = -99999999999999.0;
	addTweenAtTime(ms, tween);
	return tween;
}

public function prepareShakeTween(ms:Float, objects:Array<FlxObject>, values:Dynamic, ?endValues:Dynamic, ?duration:Float, ?options:Dynamic):FlxTween {
	final tween = new ExtShakeTween(options, FlxTween.globalManager);
	tween.tween(objects, values, endValues, duration);
	FlxTween.globalManager.add(tween, true);
	tween._secondsSinceStart = -99999999999999.0;
	addTweenAtTime(ms, tween);
	return tween;
}

public function addTweenAtTime(ms:Float, tween:FlxTween) {
	final data = [ms, tween];

	if (timeTweensIndex == null) timeTweens.push(data);
	else {
		timeTweensNeedUpdate = true;

		for (i in timeTweensIndex...timeTweens.length) {
			if (ms <= timeTweens[i][0]) {
				timeTweens.insert(i, data);
				return;
			}
		}
		timeTweens.push(data);
	}
}

public function sortTimeTweens() {
	timeTweens.sort((a:Array<Dynamic>, b:Array<Dynamic>) -> {
		return a[0] > b[0] ? 1 : -1;
	});

	if (timeTweensIndex == null) timeTweensIndex = 0;
	else {
		timeTweensIndex = 0;
		while (timeTweensIndex < timeTweens.length && getSequenceTimePosition() >= timeTweens[timeTweensIndex][0]) timeTweensIndex++;
	}
}

public function skipAnim(animController:FlxAnimationController, skip:Float) {
	animController.update(skip);
}

public function prepareTimeAnim(ms:Float, animController:FlxAnimationController) {
	skipAnim(animController, (getSequenceTimePosition() - ms) * 0.001);
}

final timeVideos:Array<Array<Dynamic>> = [];
final loadTimeVideos:Array<Array<Dynamic>> = [];
final activeTimeVideos:Array<Array<Dynamic>> = [];
var timeVideosLoadIndex:Null<Int>;
var timeVideosIndex:Null<Int>;

public function addVideoAtTime(ms:Float, video:Dynamic/*OneOfTwo<Video, FlxInternalVideo>*/, ?onPlay:Void->Void,
		?onComplete:Void->Void, ?location:Dynamic, ?options:Array<String>)
{
	if (location != null) addLoadVideoAtTime(ms, video, location, options);

	if (video.bitmap != null) {
		try { video.autoPause = false; } catch (e:Any) {}
		video = video.bitmap;
	}

	final data = [ms, video, onPlay, onComplete];

	if (timeVideosIndex == null) timeVideos.push(data);
	else {
		for (i in timeVideosIndex...timeVideos.length) {
			if (ms <= timeVideos[i][0]) {
				timeVideos.insert(i, data);
				return;
			}
		}
		timeVideos.push(data);
	}
}

function addLoadVideoAtTime(ms:Float, video:Dynamic/*OneOfTwo<Video, FlxInternalVideo>*/, ?location:Dynamic, ?options:Array<String>) {
	final data = [ms - 5000, video, location, options];

	if (timeVideosLoadIndex == null) loadTimeVideos.push(data);
	else {
		for (i in timeVideosLoadIndex...loadTimeVideos.length) {
			if (ms <= loadTimeVideos[i][0]) {
				loadTimeVideos.insert(i, data);
				return;
			}
		}
		loadTimeVideos.push(data);
	}
}

public function sortTimeVideos() {
	timeVideos.sort((a:Array<Dynamic>, b:Array<Dynamic>) -> {
		return a[0] > b[0] ? 1 : -1;
	});

	if (timeVideosIndex == null) timeVideosIndex = 0;
	else {
		timeVideosIndex = 0;
		while (timeVideosIndex < timeVideos.length && getSequenceTimePosition() >= timeVideos[timeVideosIndex][0]) timeVideosIndex++;
	}

	loadTimeVideos.sort((a:Array<Dynamic>, b:Array<Dynamic>) -> {
		return a[0] > b[0] ? 1 : -1;
	});

	if (timeVideosLoadIndex == null) timeVideosLoadIndex = 0;
	else {
		timeVideosLoadIndex = 0;
		while (timeVideosLoadIndex < loadTimeVideos.length && getSequenceTimePosition() >= loadTimeVideos[timeVideosLoadIndex][0])
			timeVideosLoadIndex++;
	}
}

var timePosition:Float;
//var lastTimePosition:Null<Float>;

function create() {
	bringScriptToFirst();
}

function postCreate() {
	sortTimeFunctions();
	sortTimeTweens();
	sortTimeVideos();
}

function updateTimeFunctions() {
	timeFunctionsNeedUpdate = false;

	if (timeFunctionsIndex != null) {
		while (timeFunctionsIndex < timeFunctions.length && timePosition >= timeFunctions[timeFunctionsIndex][0]) {
			timeFunctions[timeFunctionsIndex][1]();
			timeFunctionsIndex++;
		}
	}
}

function updateTimeTweens() {
	timeTweensNeedUpdate = false;

	if (timeTweensIndex != null) {
		while (timeTweensIndex < timeTweens.length && timePosition >= timeTweens[timeTweensIndex][0]) {
			activeTimeTweens.push(timeTweens[timeTweensIndex]);
			timeTweensIndex++;
		}
	}

	var i = activeTimeTweens.length, tween:FlxTween;
	while (i-- > 0) {
		tween = activeTimeTweens[i][1];

		final sec = (timePosition - activeTimeTweens[i][0]) * 0.001;
		final end = tween.duration + (tween.executions > 0 ? tween.loopDelay : tween.startDelay);

		if (sec >= end) {
			activeTimeTweens.remove(activeTimeTweens[i]);
			tween._secondsSinceStart = end - 0.0001;
			try {tween.update(0);} catch (e:Any) {}
			tween._secondsSinceStart = end;
		}
		else {
			tween._secondsSinceStart = sec;
			try {tween.update(0);} catch (e:Any) {}
		}
		tween._secondsSinceStart -= FlxG.elapsed;
	}
}

function updateTimeVideos() {
	if (timeVideosLoadIndex != null) {
		var data:Array<Dynamic>;
		while (timeVideosLoadIndex < loadTimeVideos.length && timePosition >= (data = loadTimeVideos[timeVideosLoadIndex])[0]) {
			data[1].load(data[2], data[3]);
			data[1].play();
			data[1].pause();

			timeVideosLoadIndex++;
		}
	}

	if (timeVideosIndex != null) {
		var data:Array<Dynamic>;
		while (timeVideosIndex < timeVideos.length && timePosition >= (data = timeVideos[timeVideosIndex])[0]) {
			activeTimeVideos.push(data);

			data[1].time = timePosition - data[0];
			data[1].resume();
			if (data[2] != null) data[2](data[1]);

			timeVideosIndex++;
		}
	}

	var i = activeTimeVideos.length, video:Video;
	while (i-- > 0) {
		video = activeTimeVideos[i][1];
		if (video.duration < 0) continue;

		final ms = timePosition - activeTimeVideos[i][0];
		if (ms >= video.duration) {
			video.stop();
			if (activeTimeVideos[i][3] != null) activeTimeVideos[i][3](video);

			activeTimeVideos.remove(activeTimeVideos[i]);
		}
		// TODO: DO A DEBOUNCE CHECK HERE CUZ HXVLC 1.9.0 LAGS IN .TIME/.POSITION
		else if (activeTimeVideos[i][4] != video.position && Math.abs(video.time - ms) > 1000) {
			activeTimeVideos[i][4] = video.position;
			video.time = ms + FlxG.rawElapsed * 1000;
			//video.rate = (timePosition - lastTimePosition) * 0.001 / FlxG.rawElapsed;
		}
	}
}

var videoPaused:Bool = false;
function onFocus() {
	if (!videoPaused) return;
	videoPaused = false;

	timePosition = getSequenceTimePosition();
	for (data in activeTimeVideos) {
		data[1].time = timePosition - data[0];
		data[1].resume();
	}
}

function onFocusLost() {
	if (!FlxG.autoPause) return;
	videoPaused = true;

	for (data in activeTimeVideos) {
		if (data[1].isPlaying) data[1].pause();
	}
}

function postUpdate(elapsed:Float) {
	timePosition = getSequenceTimePosition();
	//if (lastTimePosition == null) lastTimePosition = timePosition;

	timeTweensNeedUpdate = timeFunctionsNeedUpdate = true;
	while (timeFunctionsNeedUpdate || timeTweensNeedUpdate) {
		while (timeFunctionsNeedUpdate) updateTimeFunctions();
		while (timeTweensNeedUpdate) updateTimeTweens();
	}
	updateTimeVideos();

	//lastTimePosition = timePosition;
}