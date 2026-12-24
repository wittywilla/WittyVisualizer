fn lately(x_14: f32) -> f32 {
    var x_15: f32;

    x_15 = x_14;
    let _e26 = x_15;
    let _e28 = history(_e26, 0.125f);
    let _e29 = x_15;
    let _e31 = history(_e29, 0.875f);
    let _e35 = x_15;
    let _e37 = history(_e35, 0.208f);
    let _e38 = x_15;
    let _e40 = history(_e38, 0.792f);
    let _e45 = x_15;
    let _e47 = history(_e45, 0.292f);
    let _e48 = x_15;
    let _e50 = history(_e48, 0.708f);
    let _e55 = x_15;
    let _e57 = history(_e55, 0.375f);
    let _e58 = x_15;
    let _e60 = history(_e58, 0.625f);
    let _e65 = x_15;
    let _e67 = history(_e65, 0.458f);
    let _e68 = x_15;
    let _e70 = history(_e68, 0.542f);
    return (((((0.0246f * (_e28 + _e31)) + (0.0621f * (_e37 + _e40))) + (0.1055f * (_e47 + _e50))) + (0.143f * (_e57 + _e60))) + (0.1648f * (_e67 + _e70)));
}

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

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var p_10: vec2<f32>;
    var c_3: vec3<f32>;
    var star: vec2<f32>;
    var twinkle: f32;
    var mids: f32;
    var veil: vec3<f32> = vec3(0f);
    var i_2: i32 = 0i;
    var n_2: f32;
    var height: f32;
    var x_16: f32;
    var fold: f32;
    var curtain: f32;
    var rise: f32;
    var shape: f32;
    var heard: f32;
    var tint: vec3<f32>;
    var ground: f32;

    uv_5 = uv_4;
    let _e25 = uv_5;
    let _e27 = global.iView;
    let _e30 = uv_5;
    p_10 = vec2<f32>((_e25.x * _e27.z), _e30.y);
    let _e42 = uv_5;
    c_3 = mix(vec3<f32>(0.01f, 0.02f, 0.05f), vec3<f32>(0.015f, 0.05f, 0.09f), vec3(_e42.y));
    let _e47 = p_10;
    star = floor((_e47 * 170f));
    let _e53 = star;
    let _e54 = hash_1(_e53);
    let _e58 = global.iTimes;
    let _e61 = star;
    let _e65 = hash_1((_e61 + vec2(3f)));
    let _e70 = star;
    let _e71 = hash_1(_e70);
    twinkle = (step(0.994f, _e54) * (0.5f + (0.5f * sin(((_e58.x * (1f + (_e65 * 3f))) + (_e71 * 40f))))));
    let _e80 = c_3;
    let _e83 = twinkle;
    let _e87 = uv_5;
    c_3 = (_e80 + ((vec3(0.75f) * _e83) * smoothstep(0.1f, 0.5f, _e87.y)));
    let _e93 = lately(0.36f);
    let _e95 = lately(0.46f);
    let _e98 = lately(0.56f);
    mids = (((_e93 + _e95) + _e98) / 3f);
    loop {
        let _e108 = i_2;
        if !((_e108 < 9i)) {
            break;
        }
        {
            let _e115 = i_2;
            n_2 = (f32(_e115) / 9f);
            let _e121 = n_2;
            height = (0.26f + (_e121 * 0.5f));
            let _e126 = p_10;
            let _e130 = n_2;
            x_16 = ((_e126.x * 1.15f) + (_e130 * 1.2f));
            let _e135 = x_16;
            let _e138 = global.iTimes;
            let _e143 = n_2;
            let _e146 = global.iTimes;
            let _e152 = noise(vec2<f32>(((_e135 * 1.6f) + (_e138.y * 0.07f)), ((_e143 * 3f) + (_e146.y * 0.03f))));
            fold = _e152;
            let _e154 = x_16;
            let _e157 = fold;
            let _e161 = global.iTimes;
            let _e166 = n_2;
            let _e170 = noise(vec2<f32>((((_e154 * 3.8f) + (_e157 * 2.8f)) - (_e161.y * 0.05f)), (_e166 * 5f)));
            curtain = _e170;
            let _e172 = uv_5;
            let _e174 = height;
            let _e177 = fold;
            let _e184 = n_2;
            let _e185 = history(0.08f, _e184);
            let _e187 = global.iStyle;
            rise = (((_e172.y - _e174) + (0.13f * (_e177 - 0.5f))) - ((0.012f * _e185) * _e187.x));
            let _e192 = rise;
            let _e194 = rise;
            let _e202 = rise;
            shape = (exp(((-(_e192) * _e194) * 42f)) * smoothstep(-0.06f, 0.03f, (_e202 + 0.03f)));
            let _e208 = x_16;
            let _e217 = lately((abs((fract((_e208 * 0.15f)) - 0.5f)) * 1.4f));
            heard = _e217;
            let _e220 = n_2;
            let _e224 = global.iTimes;
            let _e229 = palette(((0.32f + (_e220 * 0.3f)) + (_e224.y * 0.01f)));
            tint = mix(_e229, vec3<f32>(0.15f, 0.95f, 0.5f), vec3(0.38f));
            let _e238 = veil;
            let _e239 = tint;
            let _e240 = shape;
            let _e242 = curtain;
            let _e244 = curtain;
            let _e248 = mids;
            let _e250 = global.iStyle;
            let _e255 = heard;
            let _e257 = heard;
            veil = (_e238 + ((((_e239 * _e240) * _e242) * _e244) * ((0.55f + ((1.3f * _e248) * _e250.x)) + ((1.3f * _e255) * _e257))));
        }
        continuing {
            let _e112 = i_2;
            i_2 = (_e112 + 1i);
        }
    }
    let _e262 = c_3;
    let _e263 = veil;
    let _e266 = global.iStyle;
    let _e272 = global.iStyle;
    let _e275 = soft((_e263 * mix(1.35f, 1.6f, _e266.y)), mix(0.95f, 0.72f, _e272.y));
    c_3 = (_e262 + _e275);
    let _e279 = p_10;
    let _e285 = noise(vec2<f32>((_e279.x * 7f), 2f));
    let _e290 = p_10;
    let _e296 = noise(vec2<f32>((_e290.x * 7f), 2f));
    let _e299 = uv_5;
    ground = smoothstep((0.1f + (0.03f * _e285)), (0.085f + (0.03f * _e296)), _e299.y);
    let _e303 = c_3;
    let _e308 = ground;
    c_3 = mix(_e303, vec3<f32>(0.004f, 0.007f, 0.012f), vec3(_e308));
    let _e311 = c_3;
    return vec4<f32>(_e311.x, _e311.y, _e311.z, 1f);
}
