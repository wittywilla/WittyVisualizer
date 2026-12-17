fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var away: f32;
    var wide: f32;
    var x_14: f32;
    var heat: f32;
    var c_1: vec3<f32>;
    var now: f32;

    uv_5 = uv_4;
    let _e25 = uv_5;
    away = pow(_e25.y, 1.25f);
    let _e32 = uv_5;
    wide = mix(1f, 0.55f, _e32.y);
    let _e36 = uv_5;
    let _e40 = wide;
    x_14 = (abs(((_e36.x - 0.5f) / _e40)) * 2f);
    let _e46 = x_14;
    if (_e46 > 1f) {
        return vec4<f32>(0f, 0f, 0f, 1f);
    }
    let _e54 = x_14;
    let _e58 = away;
    let _e60 = history((_e54 * 0.92f), (1f - _e58));
    heat = _e60;
    let _e62 = heat;
    heat = pow(_e62, 1.5f);
    let _e65 = heat;
    let _e68 = x_14;
    let _e72 = global.iTimes;
    let _e77 = palette((((_e65 * 0.8f) + (_e68 * 0.1f)) + (_e72.y * 0.02f)));
    let _e80 = heat;
    c_1 = (_e77 * smoothstep(0.02f, 0.5f, _e80));
    let _e84 = c_1;
    let _e91 = heat;
    c_1 = mix(_e84, vec3<f32>(1f, 0.98f, 0.9f), vec3(smoothstep(0.65f, 1f, _e91)));
    let _e95 = c_1;
    let _e98 = uv_5;
    c_1 = (_e95 * ((smoothstep(1f, 0.6f, _e98.y) * 0.75f) + 0.25f));
    let _e106 = c_1;
    let _e109 = x_14;
    c_1 = (_e106 * smoothstep(1f, 0.86f, _e109));
    let _e114 = uv_5;
    now = smoothstep(0.012f, 0f, abs((_e114.y - 0.985f)));
    let _e121 = c_1;
    let _e122 = global.iTimes;
    let _e126 = palette((_e122.y * 0.02f));
    let _e127 = now;
    c_1 = (_e121 + ((_e126 * _e127) * 0.5f));
    let _e132 = c_1;
    let _e137 = (_e132 + vec3<f32>(0.006f, 0.008f, 0.016f));
    return vec4<f32>(_e137.x, _e137.y, _e137.z, 1f);
}
