fn beam(uv_4: vec2<f32>, centre: f32, scale: f32, side: f32, px: f32) -> f32 {
    var uv_5: vec2<f32>;
    var centre_1: f32;
    var scale_1: f32;
    var side_1: f32;
    var px_1: f32;
    var e: f32 = 0.004f;
    var local: f32;
    var a_5: f32;
    var local_1: f32;
    var b_2: f32;
    var y: f32;
    var slope: f32;
    var d: f32;
    var w: f32;

    uv_5 = uv_4;
    centre_1 = centre;
    scale_1 = scale;
    side_1 = side;
    px_1 = px;
    let _e33 = side_1;
    if (_e33 < 0.5f) {
        let _e36 = uv_5;
        let _e38 = waveL(_e36.x);
        local = _e38;
    } else {
        let _e39 = uv_5;
        let _e41 = waveR(_e39.x);
        local = _e41;
    }
    let _e43 = local;
    a_5 = _e43;
    let _e45 = side_1;
    if (_e45 < 0.5f) {
        let _e48 = uv_5;
        let _e50 = e;
        let _e52 = waveL((_e48.x + _e50));
        local_1 = _e52;
    } else {
        let _e53 = uv_5;
        let _e55 = e;
        let _e57 = waveR((_e53.x + _e55));
        local_1 = _e57;
    }
    let _e59 = local_1;
    b_2 = _e59;
    let _e61 = centre_1;
    let _e62 = a_5;
    let _e63 = scale_1;
    y = (_e61 + (_e62 * _e63));
    let _e67 = b_2;
    let _e68 = a_5;
    let _e70 = scale_1;
    let _e72 = e;
    let _e74 = global.iView;
    slope = ((((_e67 - _e68) * _e70) / _e72) / _e74.z);
    let _e78 = uv_5;
    let _e80 = y;
    let _e84 = slope;
    let _e85 = slope;
    d = (abs((_e78.y - _e80)) / sqrt((1f + (_e84 * _e85))));
    let _e92 = px_1;
    w = (2.2f * _e92);
    let _e95 = d;
    let _e97 = d;
    let _e99 = w;
    let _e100 = w;
    let _e105 = d;
    let _e108 = px_1;
    return (exp(((-(_e95) * _e97) / (_e99 * _e100))) + (0.22f * exp((-(_e105) / (9f * _e108)))));
}

fn effect(uv_6: vec2<f32>) -> vec4<f32> {
    var uv_7: vec2<f32>;
    var px_2: f32;
    var old: vec3<f32>;
    var g: vec2<f32>;
    var grid: f32;
    var fromMiddle: vec2<f32>;
    var tube: f32;
    var tint: vec3<f32>;
    var tintR: vec3<f32>;
    var scale_2: f32;
    var c_1: vec3<f32>;

    uv_7 = uv_6;
    let _e24 = global.iView;
    px_2 = (1f / _e24.y);
    let _e29 = uv_7;
    let _e30 = prev(_e29);
    let _e34 = global.iStyle;
    old = (_e30.xyz * (0.8f + (0.06f * _e34.y)));
    let _e40 = uv_7;
    g = (abs((fract(((_e40 * vec2<f32>(10f, 8f)) + vec2(0.5f))) - vec2(0.5f))) / vec2<f32>(10f, 8f));
    let _e59 = px_2;
    let _e62 = px_2;
    let _e64 = g;
    let _e66 = global.iView;
    let _e69 = g;
    grid = smoothstep((1.5f * _e59), (0.5f * _e62), min((_e64.x / _e66.z), _e69.y));
    let _e74 = uv_7;
    fromMiddle = ((_e74 - vec2(0.5f)) * 2f);
    let _e83 = fromMiddle;
    let _e84 = fromMiddle;
    tube = (1f - (0.45f * dot(_e83, _e84)));
    let _e94 = global.iTimes;
    let _e99 = palette((0.2f + (_e94.y * 0.02f)));
    tint = mix(vec3<f32>(0.25f, 1f, 0.45f), _e99, vec3(0.45f));
    let _e109 = global.iTimes;
    let _e114 = palette((0.6f + (_e109.y * 0.02f)));
    tintR = mix(vec3<f32>(0.3f, 0.75f, 1f), _e114, vec3(0.45f));
    let _e122 = global.iStyle;
    scale_2 = (0.2f * (0.7f + (0.5f * _e122.x)));
    let _e128 = tint;
    let _e129 = uv_7;
    let _e131 = scale_2;
    let _e133 = px_2;
    let _e134 = beam(_e129, 0.7f, _e131, 0f, _e133);
    let _e136 = tintR;
    let _e137 = uv_7;
    let _e139 = scale_2;
    let _e141 = px_2;
    let _e142 = beam(_e137, 0.3f, _e139, 1f, _e141);
    c_1 = ((_e128 * _e134) + (_e136 * _e142));
    let _e146 = c_1;
    let _e151 = grid;
    c_1 = (_e146 + (vec3<f32>(0.05f, 0.12f, 0.08f) * _e151));
    let _e154 = old;
    let _e155 = c_1;
    let _e156 = tube;
    let _e163 = (max(_e154, (_e155 * _e156)) + vec3<f32>(0.005f, 0.012f, 0.009f));
    return vec4<f32>(_e163.x, _e163.y, _e163.z, 1f);
}
