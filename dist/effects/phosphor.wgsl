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
    let _e26 = global.iView;
    px_2 = (1f / _e26.y);
    let _e31 = uv_7;
    let _e32 = prev(_e31);
    let _e36 = global.iStyle;
    old = (_e32.xyz * (0.8f + (0.06f * _e36.y)));
    let _e42 = uv_7;
    g = (abs((fract(((_e42 * vec2<f32>(10f, 8f)) + vec2(0.5f))) - vec2(0.5f))) / vec2<f32>(10f, 8f));
    let _e61 = px_2;
    let _e64 = px_2;
    let _e66 = g;
    let _e68 = global.iView;
    let _e71 = g;
    grid = smoothstep((1.5f * _e61), (0.5f * _e64), min((_e66.x / _e68.z), _e71.y));
    let _e76 = uv_7;
    fromMiddle = ((_e76 - vec2(0.5f)) * 2f);
    let _e85 = fromMiddle;
    let _e86 = fromMiddle;
    tube = (1f - (0.45f * dot(_e85, _e86)));
    let _e96 = global.iTimes;
    let _e101 = palette((0.2f + (_e96.y * 0.02f)));
    tint = mix(vec3<f32>(0.25f, 1f, 0.45f), _e101, vec3(0.45f));
    let _e111 = global.iTimes;
    let _e116 = palette((0.6f + (_e111.y * 0.02f)));
    tintR = mix(vec3<f32>(0.3f, 0.75f, 1f), _e116, vec3(0.45f));
    let _e124 = global.iStyle;
    scale_2 = (0.2f * (0.7f + (0.5f * _e124.x)));
    let _e130 = tint;
    let _e131 = uv_7;
    let _e133 = scale_2;
    let _e135 = px_2;
    let _e136 = beam(_e131, 0.7f, _e133, 0f, _e135);
    let _e138 = tintR;
    let _e139 = uv_7;
    let _e141 = scale_2;
    let _e143 = px_2;
    let _e144 = beam(_e139, 0.3f, _e141, 1f, _e143);
    c_1 = ((_e130 * _e136) + (_e138 * _e144));
    let _e148 = c_1;
    let _e153 = grid;
    c_1 = (_e148 + (vec3<f32>(0.05f, 0.12f, 0.08f) * _e153));
    let _e156 = old;
    let _e157 = c_1;
    let _e158 = tube;
    let _e165 = (max(_e156, (_e157 * _e158)) + vec3<f32>(0.005f, 0.012f, 0.009f));
    return vec4<f32>(_e165.x, _e165.y, _e165.z, 1f);
}
