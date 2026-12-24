fn rose(c_1: vec3<f32>) -> vec3<f32> {
    var c_2: vec3<f32>;
    var lack: f32;

    c_2 = c_1;
    let _e27 = c_2;
    let _e30 = c_2;
    let _e33 = c_2;
    let _e35 = c_2;
    let _e39 = c_2;
    let _e41 = c_2;
    lack = max(0f, ((((0.38f * _e27.x) * _e30.x) - (_e33.y * _e35.y)) - (_e39.z * _e41.z)));
    let _e47 = c_2;
    let _e49 = c_2;
    let _e54 = c_2;
    let _e61 = lack;
    let _e65 = sqrt(((max(_e49.yz, vec2(0f)) * max(_e54.yz, vec2(0f))) + vec2((0.5f * _e61))));
    return vec3<f32>(_e47.x, _e65.x, _e65.y);
}

fn lately(x_14: f32) -> f32 {
    var x_15: f32;

    x_15 = x_14;
    let _e26 = x_15;
    let _e28 = history(_e26, 0.143f);
    let _e29 = x_15;
    let _e31 = history(_e29, 0.857f);
    let _e35 = x_15;
    let _e37 = history(_e35, 0.286f);
    let _e38 = x_15;
    let _e40 = history(_e38, 0.714f);
    let _e45 = x_15;
    let _e47 = history(_e45, 0.429f);
    let _e48 = x_15;
    let _e50 = history(_e48, 0.571f);
    return (((0.0538f * (_e28 + _e31)) + (0.1746f * (_e37 + _e40))) + (0.2716f * (_e47 + _e50)));
}

fn lit(c_3: vec3<f32>, light: f32) -> vec3<f32> {
    var c_4: vec3<f32>;
    var light_1: f32;
    var EYE: vec3<f32> = vec3<f32>(0.2126f, 0.7152f, 0.0722f);

    c_4 = c_3;
    light_1 = light;
    let _e27 = c_4;
    c_4 = (max(_e27, vec3(0f)) + vec3(0.001f));
    let _e34 = c_4;
    let _e35 = c_4;
    let _e37 = c_4;
    let _e40 = c_4;
    let _e45 = rose((_e34 / vec3(max(max(_e35.x, _e37.y), _e40.z))));
    c_4 = _e45;
    let _e51 = c_4;
    let _e54 = light_1;
    let _e55 = c_4;
    let _e56 = c_4;
    let _e58 = EYE;
    c_4 = mix(_e51, vec3(1f), vec3(clamp(((_e54 - dot((_e55 * _e56), _e58)) * 1.2f), 0f, 0.6f)));
    let _e68 = c_4;
    let _e70 = light_1;
    let _e71 = c_4;
    let _e72 = c_4;
    let _e74 = EYE;
    return (_e68 * min(1f, sqrt((_e70 / dot((_e71 * _e72), _e74)))));
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var away: f32;
    var wide: f32;
    var x_16: f32;
    var age_2: f32;
    var loud: f32;
    var heat: f32;
    var body: f32;
    var c_5: vec3<f32>;
    var crest: f32;
    var now: f32;

    uv_5 = uv_4;
    let _e25 = uv_5;
    away = pow(_e25.y, 1.25f);
    let _e32 = uv_5;
    wide = mix(1f, 0.55f, _e32.y);
    let _e36 = uv_5;
    let _e40 = wide;
    x_16 = (abs(((_e36.x - 0.5f) / _e40)) * 2f);
    let _e46 = x_16;
    if (_e46 > 1f) {
        return vec4<f32>(0f, 0f, 0f, 1f);
    }
    let _e55 = away;
    age_2 = (1f - _e55);
    let _e58 = x_16;
    let _e61 = age_2;
    let _e62 = history((_e58 * 0.92f), _e61);
    loud = _e62;
    let _e64 = loud;
    heat = pow(_e64, 1.5f);
    let _e71 = x_16;
    let _e74 = lately((_e71 * 0.92f));
    let _e77 = x_16;
    let _e80 = peak((_e77 * 0.92f));
    body = smoothstep(0.05f, 0.7f, ((0.5f * _e74) + (0.46f * _e80)));
    let _e85 = heat;
    let _e88 = x_16;
    let _e92 = global.iTimes;
    let _e97 = palette((((_e85 * 0.8f) + (_e88 * 0.1f)) + (_e92.y * 0.02f)));
    let _e100 = global.iStyle;
    let _e103 = body;
    let _e107 = heat;
    let _e112 = global.iStyle;
    let _e117 = lit(_e97, ((mix(0.51f, 0.46f, _e100.y) * _e103) * mix((0.85f + (0.15f * _e107)), 1f, (0.6f * _e112.y))));
    c_5 = _e117;
    let _e121 = loud;
    let _e122 = x_16;
    let _e125 = age_2;
    let _e128 = history((_e122 * 0.92f), (_e125 + 0.025f));
    crest = smoothstep(0.08f, 0.4f, (_e121 - _e128));
    let _e132 = c_5;
    let _e134 = c_5;
    let _e137 = x_16;
    let _e140 = global.iTimes;
    let _e147 = palette((((_e137 * 0.1f) + (_e140.y * 0.02f)) + 0.6f));
    let _e149 = crest;
    let _e153 = global.iStyle;
    c_5 = (_e132 + ((((vec3(1f) - _e134) * _e147) * _e149) * mix(0.16f, 0.08f, _e153.y)));
    let _e158 = c_5;
    let _e161 = uv_5;
    c_5 = (_e158 * ((smoothstep(1f, 0.6f, _e161.y) * 0.75f) + 0.25f));
    let _e169 = c_5;
    let _e172 = x_16;
    c_5 = (_e169 * smoothstep(1f, 0.86f, _e172));
    let _e177 = uv_5;
    now = smoothstep(0.012f, 0f, abs((_e177.y - 0.985f)));
    let _e184 = c_5;
    let _e185 = global.iTimes;
    let _e189 = palette((_e185.y * 0.02f));
    let _e190 = now;
    c_5 = (_e184 + ((_e189 * _e190) * 0.5f));
    let _e195 = c_5;
    let _e200 = (_e195 + vec3<f32>(0.006f, 0.008f, 0.016f));
    return vec4<f32>(_e200.x, _e200.y, _e200.z, 1f);
}
