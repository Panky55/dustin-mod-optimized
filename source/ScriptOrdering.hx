// importing a script in source is copying the code into the script thats importing
// so all of these are different for scripts that imports this

var scripts:Dynamic = this.scripts != null ? this.scripts : this.stateScripts;
var _params:Array<Dynamic> = [];
var _afterTemp:Int = -1;
function bringScriptToFirst(?func:String, ?param:Dynamic) {
	var idx = scripts.scripts.indexOf(__script__);
	if (idx == 0) return;

	scripts.scripts.remove(__script__);
	if (func != null && idx < scripts.scripts.length) {
		_params[0] = param;
		scripts.scripts[idx].call(func, _params);
	}
	scripts.scripts.insert(0, __script__);
}
function bringScriptToLast(?func:String, ?param:Dynamic):Bool {
	var idx = scripts.scripts.indexOf(__script__);
	if (idx == scripts.scripts.length - 1) return true;
	scripts.scripts.remove(__script__);
	if (func != null) {
		_params[0] = param;
		scripts.scripts[idx].call(func, _params);
	}
	scripts.scripts.push(__script__);
	return false;
}
function afterCall():Bool {
	if (_afterTemp == -1) {
		_afterTemp = scripts.scripts.indexOf(__script__);
		scripts.scripts.remove(__script__);
		scripts.scripts.push(__script__);
		return false;
	}
	scripts.scripts.remove(__script__);
	scripts.scripts.insert(_afterTemp, __script__);
	_afterTemp = -1;
	return true;
}
function preAfterCall(func:String, ?param:Dynamic) {
	_params[0] = param;
	scripts.scripts[_afterTemp].call(func, _params);
}
function setScriptPack(scriptPack:Dynamic) {
	scripts = scriptPack;
}