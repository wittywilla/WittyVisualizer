fn soft(c_1: vec3<f32>, most: f32) -> vec3<f32> {
    var c_2: vec3<f32>;
    var most_1: f32;
    var top: f32;

    c_2 = c_1;
    most_1 = most;
    let _e27 = c_2;
    let _e29 = c_2;
    let _e32 = c_2;
    top = max(max(_e27.x, _e29.y), max(_e32.z, 0.0001f));
    let _e38 = c_2;
    let _e39 = most_1;
    let _e41 = top;
    let _e43 = most_1;
    let _e48 = top;
    return (_e38 * ((_e39 * (1f - exp((-(_e41) / _e43)))) / _e48));
}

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
    let _e35 = side_1;
    if (_e35 < 0.5f) {
        let _e38 = uv_5;
        let _e40 = waveL(_e38.x);
        local = _e40;
    } else {
        let _e41 = uv_5;
        let _e43 = waveR(_e41.x);
        local = _e43;
    }
    let _e45 = local;
    a_5 = _e45;
    let _e47 = side_1;
    if (_e47 < 0.5f) {
        let _e50 = uv_5;
        let _e52 = e;
        let _e54 = waveL((_e50.x + _e52));
        local_1 = _e54;
    } else {
        let _e55 = uv_5;
        let _e57 = e;
        let _e59 = waveR((_e55.x + _e57));
        local_1 = _e59;
    }
    let _e61 = local_1;
    b_2 = _e61;
    let _e63 = centre_1;
    let _e64 = a_5;
    let _e65 = scale_1;
    y = (_e63 + (_e64 * _e65));
    let _e69 = b_2;
    let _e70 = a_5;
    let _e72 = scale_1;
    let _e74 = e;
    let _e76 = global.iView;
    slope = ((((_e69 - _e70) * _e72) / _e74) / _e76.z);
    let _e80 = uv_5;
    let _e82 = y;
    let _e86 = slope;
    let _e87 = slope;
    d = (abs((_e80.y - _e82)) / sqrt((1f + (_e86 * _e87))));
    let _e94 = px_1;
    w = (2.2f * _e94);
    let _e97 = d;
    let _e99 = d;
    let _e101 = w;
    let _e102 = w;
    let _e107 = d;
    let _e110 = px_1;
    return (exp(((-(_e97) * _e99) / (_e101 * _e102))) + (0.22f * exp((-(_e107) / (9f * _e110)))));
}

fn effect(uv_6: vec2<f32>) -> vec4<f32> {
    var uv_7: vec2<f32>;
    var px_2: f32;
    var hold: f32;
    var old: vec3<f32>;
    var g: vec2<f32>;
    var grid: f32;
    var fromMiddle: vec2<f32>;
    var tube: f32;
    var tint: vec3<f32>;
    var tintR: vec3<f32>;
    var scale_2: f32;
    var c_3: vec3<f32>;

    uv_7 = uv_6;
    let _e26 = global.iView;
    px_2 = (1f / _e26.y);
    let _e33 = global.iStyle;
    hold = (0.86f + (0.095f * _e33.y));
    let _e38 = uv_7;
    let _e39 = prev(_e38);
    let _e41 = hold;
    old = (_e39.xyz * _e41);
    let _e44 = uv_7;
    g = (abs((fract(((_e44 * vec2<f32>(10f, 8f)) + vec2(0.5f))) - vec2(0.5f))) / vec2<f32>(10f, 8f));
    let _e63 = px_2;
    let _e66 = px_2;
    let _e68 = g;
    let _e70 = global.iView;
    let _e73 = g;
    grid = smoothstep((1.5f * _e63), (0.5f * _e66), min((_e68.x / _e70.z), _e73.y));
    let _e78 = uv_7;
    fromMiddle = ((_e78 - vec2(0.5f)) * 2f);
    let _e87 = fromMiddle;
    let _e88 = fromMiddle;
    tube = (1f - (0.45f * dot(_e87, _e88)));
    let _e98 = global.iTimes;
    let _e103 = palette((0.2f + (_e98.y * 0.02f)));
    tint = mix(vec3<f32>(0.25f, 1f, 0.45f), _e103, vec3(0.45f));
    let _e113 = global.iTimes;
    let _e118 = palette((0.6f + (_e113.y * 0.02f)));
    tintR = mix(vec3<f32>(0.3f, 0.75f, 1f), _e118, vec3(0.45f));
    let _e126 = global.iStyle;
    scale_2 = (0.2f * (0.7f + (0.5f * _e126.x)));
    let _e132 = tint;
    let _e133 = uv_7;
    let _e135 = scale_2;
    let _e137 = px_2;
    let _e138 = beam(_e133, 0.7f, _e135, 0f, _e137);
    let _e140 = tintR;
    let _e141 = uv_7;
    let _e143 = scale_2;
    let _e145 = px_2;
    let _e146 = beam(_e141, 0.3f, _e143, 1f, _e145);
    c_3 = ((_e132 * _e138) + (_e140 * _e146));
    let _e150 = c_3;
    let _e155 = grid;
    c_3 = (_e150 + (vec3<f32>(0.05f, 0.12f, 0.08f) * _e155));
    let _e158 = old;
    let _e159 = old;
    let _e160 = c_3;
    let _e161 = tube;
    let _e166 = soft(((_e160 * _e161) * 1.6f), 1f);
    let _e169 = global.iStyle;
    c_3 = max(_e158, mix(_e159, _e166, vec3(mix(0.8f, 0.36f, _e169.y))));
    let _e175 = c_3;
    let _e182 = global.iStyle;
    let _e188 = hold;
    let _e191 = (_e175 + ((vec3<f32>(0.022f, 0.066f, 0.045f) * (1f + (0.6f * _e182.y))) * (1f - _e188)));
    return vec4<f32>(_e191.x, _e191.y, _e191.z, 1f);
}
