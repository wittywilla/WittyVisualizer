fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var away: f32;
    var wide: f32;
    var x_14: f32;
    var heat: f32;
    var c_1: vec3<f32>;
    var now: f32;

    uv_5 = uv_4;
    let _e23 = uv_5;
    away = pow(_e23.y, 1.25f);
    let _e30 = uv_5;
    wide = mix(1f, 0.55f, _e30.y);
    let _e34 = uv_5;
    let _e38 = wide;
    x_14 = (abs(((_e34.x - 0.5f) / _e38)) * 2f);
    let _e44 = x_14;
    if (_e44 > 1f) {
        return vec4<f32>(0f, 0f, 0f, 1f);
    }
    let _e52 = x_14;
    let _e56 = away;
    let _e58 = history((_e52 * 0.92f), (1f - _e56));
    heat = _e58;
    let _e60 = heat;
    heat = pow(_e60, 1.5f);
    let _e63 = heat;
    let _e66 = x_14;
    let _e70 = global.iTimes;
    let _e75 = palette((((_e63 * 0.8f) + (_e66 * 0.1f)) + (_e70.y * 0.02f)));
    let _e78 = heat;
    c_1 = (_e75 * smoothstep(0.02f, 0.5f, _e78));
    let _e82 = c_1;
    let _e89 = heat;
    c_1 = mix(_e82, vec3<f32>(1f, 0.98f, 0.9f), vec3(smoothstep(0.65f, 1f, _e89)));
    let _e93 = c_1;
    let _e96 = uv_5;
    c_1 = (_e93 * ((smoothstep(1f, 0.6f, _e96.y) * 0.75f) + 0.25f));
    let _e104 = c_1;
    let _e107 = x_14;
    c_1 = (_e104 * smoothstep(1f, 0.86f, _e107));
    let _e112 = uv_5;
    now = smoothstep(0.012f, 0f, abs((_e112.y - 0.985f)));
    let _e119 = c_1;
    let _e120 = global.iTimes;
    let _e124 = palette((_e120.y * 0.02f));
    let _e125 = now;
    c_1 = (_e119 + ((_e124 * _e125) * 0.5f));
    let _e130 = c_1;
    let _e135 = (_e130 + vec3<f32>(0.006f, 0.008f, 0.016f));
    return vec4<f32>(_e135.x, _e135.y, _e135.z, 1f);
}
