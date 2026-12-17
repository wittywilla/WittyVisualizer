fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var p_10: vec2<f32>;
    var c_1: vec3<f32>;
    var star: vec2<f32>;
    var twinkle: f32;
    var i_2: i32 = 0i;
    var n_2: f32;
    var height: f32;
    var x_14: f32;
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
    c_1 = mix(vec3<f32>(0.01f, 0.02f, 0.05f), vec3<f32>(0.015f, 0.05f, 0.09f), vec3(_e42.y));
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
    let _e80 = c_1;
    let _e83 = twinkle;
    let _e87 = uv_5;
    c_1 = (_e80 + ((vec3(0.75f) * _e83) * smoothstep(0.1f, 0.5f, _e87.y)));
    loop {
        let _e94 = i_2;
        if !((_e94 < 9i)) {
            break;
        }
        {
            let _e101 = i_2;
            n_2 = (f32(_e101) / 9f);
            let _e107 = n_2;
            height = (0.26f + (_e107 * 0.5f));
            let _e112 = p_10;
            let _e116 = n_2;
            x_14 = ((_e112.x * 1.15f) + (_e116 * 1.2f));
            let _e121 = x_14;
            let _e124 = global.iTimes;
            let _e129 = n_2;
            let _e132 = global.iTimes;
            let _e138 = noise(vec2<f32>(((_e121 * 1.6f) + (_e124.y * 0.07f)), ((_e129 * 3f) + (_e132.y * 0.03f))));
            fold = _e138;
            let _e140 = x_14;
            let _e143 = fold;
            let _e147 = global.iTimes;
            let _e152 = n_2;
            let _e156 = noise(vec2<f32>((((_e140 * 3.8f) + (_e143 * 2.8f)) - (_e147.y * 0.05f)), (_e152 * 5f)));
            curtain = _e156;
            let _e158 = uv_5;
            let _e160 = height;
            let _e163 = fold;
            rise = ((_e158.y - _e160) + (0.13f * (_e163 - 0.5f)));
            let _e169 = rise;
            let _e171 = rise;
            let _e179 = rise;
            shape = (exp(((-(_e169) * _e171) * 42f)) * smoothstep(-0.06f, 0.03f, (_e179 + 0.03f)));
            let _e185 = x_14;
            let _e191 = spectrum((fract((_e185 * 0.3f)) * 0.7f));
            heard = _e191;
            let _e194 = n_2;
            let _e198 = global.iTimes;
            let _e203 = palette(((0.32f + (_e194 * 0.3f)) + (_e198.y * 0.01f)));
            tint = mix(_e203, vec3<f32>(0.15f, 0.95f, 0.5f), vec3(0.38f));
            let _e212 = c_1;
            let _e213 = tint;
            let _e214 = shape;
            let _e216 = curtain;
            let _e218 = curtain;
            let _e222 = global.iBands;
            let _e225 = global.iStyle;
            let _e230 = heard;
            let _e232 = heard;
            c_1 = (_e212 + ((((_e213 * _e214) * _e216) * _e218) * ((0.18f + ((0.75f * _e222.y) * _e225.x)) + ((0.65f * _e230) * _e232))));
        }
        continuing {
            let _e98 = i_2;
            i_2 = (_e98 + 1i);
        }
    }
    let _e239 = p_10;
    let _e245 = noise(vec2<f32>((_e239.x * 7f), 2f));
    let _e250 = p_10;
    let _e256 = noise(vec2<f32>((_e250.x * 7f), 2f));
    let _e259 = uv_5;
    ground = smoothstep((0.1f + (0.03f * _e245)), (0.085f + (0.03f * _e256)), _e259.y);
    let _e263 = c_1;
    let _e268 = ground;
    c_1 = mix(_e263, vec3<f32>(0.004f, 0.007f, 0.012f), vec3(_e268));
    let _e271 = c_1;
    return vec4<f32>(_e271.x, _e271.y, _e271.z, 1f);
}
