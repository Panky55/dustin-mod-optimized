import flixel.math.FlxPoint;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxTween.FlxTweenManager;
/*import flixel.tweens.FlxTween.TweenOptions;*/
import flixel.util.FlxAxes;
import flixel.util.typeLimit.OneOfTwo;
import flixel.FlxObject;

class ExtShakeTween extends FlxTween {
	var _objects:FlxObject;
	var _startX:Null<Float>;
	var _startY:Null<Float>;
	var _startAngle:Null<Float>;
	var _rangeX:Float;
	var _rangeY:Float;
	var _rangeAngle:Float;
	var _prevChanges:Array<Dynamic>;

	function new(options:Dynamic/*TweenOptions*/, ?manager:FlxTweenManager) {
		super(options, manager);
	}

	public function tween(objects:Array<FlxObject>, properties:Dynamic, ?endProperties:Dynamic, duration:Float):ExtShakeTween {
		_objects = objects;
		if (_prevChanges == null) _prevChanges = [];

		for (i in _prevChanges.length..._objects.length) {
			final object = _objects[i], data = _prevChanges[i] = {};
			if (_startX != null) data.x = 0;
			if (_startY != null) data.y = 0;
			if (_startAngle != null) data.angle = 0;
		}

		for (field in Reflect.fields(properties)) {
			final value = Reflect.getProperty(properties, field);
			var endValue = endProperties == null ? null : Reflect.getProperty(endProperties, field);
			if (endValue == null) endValue = value;

			switch (field.toLowerCase()) {
				case "x":
					_startX = value;
					_rangeX = endValue - value;
				case "y":
					_startY = value;
					_rangeY = endValue - value;
				case "angle":
					_startAngle = value;
					_rangeAngle = endValue - value;
			}
		}

		this.duration = duration;
		return this;
	}

	function shakeFinish() {
		if (_objects == null) return;

		for (i => object in _objects) {
			final prev = _prevChanges[i];
			if ((object is FlxCamera)) {
				object.scroll.x -= prev.x;
				object.scroll.y -= prev.y;
			}
			else {
				object.offset.x -= prev.x;
				object.offset.y -= prev.y;
			}
			object.angle -= prev.angle;
			prev.x = 0;
			prev.y = 0;
			prev.angle = 0;
		}

		_objects = null;
		_startX = null;
		_startY = null;
		_startAngle = null;
		_prevChanges = null;
	}

	override function destroy() {
		super.destroy();
		shakeFinish();
	}

	override function update(elapsed:Float) {
		final delay = (executions > 0) ? loopDelay : startDelay;

		if (_secondsSinceStart < delay)
			super.update(elapsed);
		else {
			super.update(elapsed);

			if (finished) shakeFinish();
			else if (active) {
				final x = _startX != null ? FlxG.random.float(-_startX - _rangeX * scale, _startX + _rangeX * scale) : 0;
				final y = _startY != null ? FlxG.random.float(-_startY - _rangeY * scale, _startY + _rangeY * scale) : 0;
				final angle = _startAngle != null ? FlxG.random.float(-_startAngle - _rangeAngle * scale, _startAngle + _rangeAngle * scale) : 0;
				for (i => object in _objects) {
					final prev = _prevChanges[i];
					if ((object is FlxCamera)) {
						if (x != 0) object.scroll.x += -prev.x + (prev.x = x);
						if (y != 0) object.scroll.y += -prev.y + (prev.y = y);
					}
					else {
						if (x != 0) object.offset.x += -prev.x + (prev.x = x);
						if (y != 0) object.offset.y += -prev.y + (prev.y = y);
					}
					if (angle != 0) object.angle += -prev.angle + (prev.angle = angle);
				}
			}
		}
	}
}