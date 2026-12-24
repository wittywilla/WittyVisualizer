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

fn soft(c_3: vec3<f32>, most: f32) -> vec3<f32> {
    var c_4: vec3<f32>;
    var most_1: f32;
    var top: f32;

    c_4 = c_3;
    most_1 = most;
    let _e27 = c_4;
    let _e29 = c_4;
    let _e32 = c_4;
    top = max(max(_e27.x, _e29.y), max(_e32.z, 0.0001f));
    let _e38 = c_4;
    let _e39 = most_1;
    let _e41 = top;
    let _e43 = most_1;
    let _e48 = top;
    return (_e38 * ((_e39 * (1f - exp((-(_e41) / _e43)))) / _e48));
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var p_10: vec2<f32>;
    var r: f32;
    var a_5: f32;
    var c_5: vec3<f32>;
    var low: f32;
    var middle: f32;
    var top_1: f32;
    var light: vec3<f32> = vec3(0f);
    var sum: f32 = 0f;
    var i_2: i32 = 0i;
    var n_2: f32;
    var radius: f32;
    var wobble: f32;
    var d: f32;
    var glow: f32;
    var local: f32;
    var heard: f32;
    var g: f32;

    uv_5 = uv_4;
    let _e25 = uv_5;
    let _e26 = centred(_e25);
    p_10 = _e26;
    let _e28 = p_10;
    r = length(_e28);
    let _e31 = p_10;
    let _e33 = p_10;
    a_5 = atan2(_e31.y, _e33.x);
    let _e47 = r;
    c_5 = mix(vec3<f32>(0.01f, 0.01f, 0.03f), vec3<f32>(0.03f, 0.02f, 0.07f), vec3(smoothstep(1.1f, 0f, _e47)));
    let _e53 = lately(0.06f);
    low = _e53;
    let _e56 = lately(0.3f);
    middle = _e56;
    let _e59 = lately(0.55f);
    top_1 = _e59;
    loop {
        let _e68 = i_2;
        if !((_e68 < 6i)) {
            break;
        }
        {
            let _e75 = i_2;
            n_2 = (f32(_e75) / 6f);
            let _e81 = n_2;
            let _e86 = low;
            let _e88 = global.iStyle;
            let _e93 = global.iTimes;
            let _e97 = n_2;
            radius = (((0.16f + (_e81 * 0.17f)) + ((0.05f * _e86) * _e88.x)) + (0.012f * sin(((_e93.y * 0.3f) + (_e97 * 6f)))));
            let _e106 = a_5;
            let _e108 = i_2;
            let _e112 = global.iTimes;
            let _e115 = n_2;
            let _e124 = middle;
            let _e125 = global.iStyle;
            wobble = ((0.012f * sin(((_e106 * (3f + f32(_e108))) + (_e112.y * (0.25f + (_e115 * 0.2f)))))) * (0.4f + (_e124 * _e125.x)));
            let _e131 = r;
            let _e132 = radius;
            let _e134 = wobble;
            d = abs(((_e131 - _e132) - _e134));
            let _e138 = d;
            let _e140 = d;
            let _e146 = d;
            glow = (exp(((-(_e138) * _e140) * 700f)) + ((0.35f * exp((-(_e146) * 18f))) * 0.25f));
            let _e156 = n_2;
            if (_e156 < 0.4f) {
                let _e159 = low;
                let _e160 = middle;
                let _e161 = n_2;
                local = mix(_e159, _e160, (_e161 * 2.5f));
            } else {
                let _e165 = middle;
                let _e166 = top_1;
                let _e167 = n_2;
                local = mix(_e165, _e166, ((_e167 - 0.4f) * 2.5f));
            }
            let _e174 = local;
            heard = _e174;
            let _e176 = glow;
            let _e179 = heard;
            let _e181 = global.iStyle;
            g = (_e176 * (0.5f + ((1.1f * _e179) * _e181.x)));
            let _e187 = sum;
            let _e188 = g;
            let _e189 = g;
            sum = (_e187 + (_e188 * _e189));
            let _e192 = light;
            let _e194 = n_2;
            let _e198 = global.iTimes;
            let _e203 = palette(((0.3f + (_e194 * 0.75f)) + (_e198.y * 0.01f)));
            let _e204 = rose(_e203);
            let _e205 = g;
            let _e207 = g;
            light = (_e192 + ((_e204 * _e205) * _e207));
        }
        continuing {
            let _e72 = i_2;
            i_2 = (_e72 + 1i);
        }
    }
    let _e210 = c_5;
    let _e211 = light;
    let _e212 = sum;
    let _e221 = soft(((_e211 / vec3(sqrt(max(_e212, 0.000001f)))) * 6f), 0.95f);
    c_5 = (_e210 + _e221);
    let _e223 = c_5;
    return vec4<f32>(_e223.x, _e223.y, _e223.z, 1f);
}
