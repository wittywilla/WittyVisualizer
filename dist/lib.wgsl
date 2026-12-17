struct Frame {
    iTimes: vec4<f32>,
    iBands: vec4<f32>,
    iStyle: vec4<f32>,
    iView: vec4<f32>,
    iPalA: vec4<f32>,
    iPalB: vec4<f32>,
    iPalC: vec4<f32>,
    iPalD: vec4<f32>,
    iParams: vec4<f32>,
}

@group(0) @binding(0)
var<uniform> global: Frame;

@group(0) @binding(1)
var iAudio: texture_2d<f32>;

@group(0) @binding(2)
var iPrev: texture_2d<f32>;

@group(0) @binding(3)
var iSamp: sampler;

fn wv_row(x: f32, row: f32) -> f32 {
    var x_1: f32;
    var row_1: f32;

    x_1 = x;
    row_1 = row;
    let _e25 = x_1;
    let _e26 = row_1;
    let _e33 = textureSampleLevel(iAudio, iSamp, vec2<f32>(_e25, ((_e26 + 0.5f) / 68f)), 0f);
    return _e33.x;
}

fn spectrum(x_2: f32) -> f32 {
    var x_3: f32;

    x_3 = x_2;
    let _e23 = x_3;
    let _e25 = wv_row(_e23, 0f);
    return _e25;
}

fn waveL(x_4: f32) -> f32 {
    var x_5: f32;

    x_5 = x_4;
    let _e23 = x_5;
    let _e25 = wv_row(_e23, 1f);
    return ((_e25 * 2f) - 1f);
}

fn waveR(x_6: f32) -> f32 {
    var x_7: f32;

    x_7 = x_6;
    let _e23 = x_7;
    let _e25 = wv_row(_e23, 2f);
    return ((_e25 * 2f) - 1f);
}

fn wave(x_8: f32) -> f32 {
    var x_9: f32;

    x_9 = x_8;
    let _e24 = x_9;
    let _e25 = waveL(_e24);
    let _e26 = x_9;
    let _e27 = waveR(_e26);
    return (0.5f * (_e25 + _e27));
}

fn peak(x_10: f32) -> f32 {
    var x_11: f32;

    x_11 = x_10;
    let _e23 = x_11;
    let _e25 = wv_row(_e23, 3f);
    return _e25;
}

fn history(x_12: f32, age: f32) -> f32 {
    var x_13: f32;
    var age_1: f32;

    x_13 = x_12;
    age_1 = age;
    let _e25 = x_13;
    let _e27 = age_1;
    let _e34 = wv_row(_e25, (4f + (clamp(_e27, 0f, 1f) * 63f)));
    return _e34;
}

fn prev(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;

    uv_1 = uv;
    let _e23 = uv_1;
    let _e26 = uv_1;
    let _e31 = textureSampleLevel(iPrev, iSamp, vec2<f32>(_e23.x, (1f - _e26.y)), 0f);
    return _e31;
}

fn palette(t: f32) -> vec3<f32> {
    var t_1: f32;

    t_1 = t;
    let _e23 = global.iPalA;
    let _e25 = global.iPalB;
    let _e28 = global.iPalC;
    let _e30 = t_1;
    let _e32 = global.iPalD;
    return (_e23.xyz + (_e25.xyz * cos((6.2831855f * ((_e28.xyz * _e30) + _e32.xyz)))));
}

fn rot(a: f32) -> mat2x2<f32> {
    var a_1: f32;
    var c: f32;
    var s: f32;

    a_1 = a;
    let _e23 = a_1;
    c = cos(_e23);
    let _e26 = a_1;
    s = sin(_e26);
    let _e29 = c;
    let _e30 = s;
    let _e32 = s;
    let _e33 = c;
    return mat2x2<f32>(vec2<f32>(_e29, -(_e30)), vec2<f32>(_e32, _e33));
}

fn centred(uv_2: vec2<f32>) -> vec2<f32> {
    var uv_3: vec2<f32>;

    uv_3 = uv_2;
    let _e23 = uv_3;
    let _e28 = global.iView;
    return ((_e23 - vec2(0.5f)) * vec2<f32>((2f * _e28.z), 2f));
}

fn hash(n: f32) -> f32 {
    var n_1: f32;

    n_1 = n;
    let _e23 = n_1;
    return fract((sin((_e23 * 127.1f)) * 43758.547f));
}

fn hash_1(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;

    p_1 = p;
    let _e23 = p_1;
    return fract((sin(dot(_e23, vec2<f32>(127.1f, 311.7f))) * 43758.547f));
}

fn hash2_(p_2: vec2<f32>) -> vec2<f32> {
    var p_3: vec2<f32>;

    p_3 = p_2;
    let _e23 = p_3;
    let _e28 = p_3;
    return fract((sin(vec2<f32>(dot(_e23, vec2<f32>(127.1f, 311.7f)), dot(_e28, vec2<f32>(269.5f, 183.3f)))) * 43758.547f));
}

fn noise(p_4: vec2<f32>) -> f32 {
    var p_5: vec2<f32>;
    var i: vec2<f32>;
    var f: vec2<f32>;

    p_5 = p_4;
    let _e23 = p_5;
    i = floor(_e23);
    let _e26 = p_5;
    f = fract(_e26);
    let _e29 = f;
    let _e30 = f;
    let _e34 = f;
    f = ((_e29 * _e30) * (vec2(3f) - (2f * _e34)));
    let _e39 = i;
    let _e40 = hash_1(_e39);
    let _e41 = i;
    let _e46 = hash_1((_e41 + vec2<f32>(1f, 0f)));
    let _e47 = f;
    let _e50 = i;
    let _e55 = hash_1((_e50 + vec2<f32>(0f, 1f)));
    let _e56 = i;
    let _e61 = hash_1((_e56 + vec2<f32>(1f, 1f)));
    let _e62 = f;
    let _e65 = f;
    return mix(mix(_e40, _e46, _e47.x), mix(_e55, _e61, _e62.x), _e65.y);
}

fn fbm(p_6: vec2<f32>) -> f32 {
    var p_7: vec2<f32>;
    var v: f32 = 0f;
    var a_2: f32 = 0.5f;
    var i_1: i32 = 0i;

    p_7 = p_6;
    loop {
        let _e29 = i_1;
        if !((_e29 < 4i)) {
            break;
        }
        {
            let _e36 = v;
            let _e37 = a_2;
            let _e38 = p_7;
            let _e39 = noise(_e38);
            v = (_e36 + (_e37 * _e39));
            let _e42 = p_7;
            p_7 = ((_e42 * 2.03f) + vec2<f32>(17f, 9f));
            let _e49 = a_2;
            a_2 = (_e49 * 0.5f);
        }
        continuing {
            let _e33 = i_1;
            i_1 = (_e33 + 1i);
        }
    }
    let _e52 = v;
    return _e52;
}

fn segment(p_8: vec2<f32>, a_3: vec2<f32>, b: vec2<f32>) -> f32 {
    var p_9: vec2<f32>;
    var a_4: vec2<f32>;
    var b_1: vec2<f32>;
    var pa: vec2<f32>;
    var ba: vec2<f32>;

    p_9 = p_8;
    a_4 = a_3;
    b_1 = b;
    let _e27 = p_9;
    let _e28 = a_4;
    pa = (_e27 - _e28);
    let _e31 = b_1;
    let _e32 = a_4;
    ba = (_e31 - _e32);
    let _e35 = pa;
    let _e36 = ba;
    let _e37 = pa;
    let _e38 = ba;
    let _e40 = ba;
    let _e41 = ba;
    return length((_e35 - (_e36 * clamp((dot(_e37, _e38) / max(dot(_e40, _e41), 0.00000001f)), 0f, 1f))));
}
