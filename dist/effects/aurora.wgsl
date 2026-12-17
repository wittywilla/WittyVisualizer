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
    let _e23 = uv_5;
    let _e25 = global.iView;
    let _e28 = uv_5;
    p_10 = vec2<f32>((_e23.x * _e25.z), _e28.y);
    let _e40 = uv_5;
    c_1 = mix(vec3<f32>(0.01f, 0.02f, 0.05f), vec3<f32>(0.015f, 0.05f, 0.09f), vec3(_e40.y));
    let _e45 = p_10;
    star = floor((_e45 * 170f));
    let _e51 = star;
    let _e52 = hash_1(_e51);
    let _e56 = global.iTimes;
    let _e59 = star;
    let _e63 = hash_1((_e59 + vec2(3f)));
    let _e68 = star;
    let _e69 = hash_1(_e68);
    twinkle = (step(0.994f, _e52) * (0.5f + (0.5f * sin(((_e56.x * (1f + (_e63 * 3f))) + (_e69 * 40f))))));
    let _e78 = c_1;
    let _e81 = twinkle;
    let _e85 = uv_5;
    c_1 = (_e78 + ((vec3(0.75f) * _e81) * smoothstep(0.1f, 0.5f, _e85.y)));
    loop {
        let _e92 = i_2;
        if !((_e92 < 9i)) {
            break;
        }
        {
            let _e99 = i_2;
            n_2 = (f32(_e99) / 9f);
            let _e105 = n_2;
            height = (0.26f + (_e105 * 0.5f));
            let _e110 = p_10;
            let _e114 = n_2;
            x_14 = ((_e110.x * 1.15f) + (_e114 * 1.2f));
            let _e119 = x_14;
            let _e122 = global.iTimes;
            let _e127 = n_2;
            let _e130 = global.iTimes;
            let _e136 = noise(vec2<f32>(((_e119 * 1.6f) + (_e122.y * 0.07f)), ((_e127 * 3f) + (_e130.y * 0.03f))));
            fold = _e136;
            let _e138 = x_14;
            let _e141 = fold;
            let _e145 = global.iTimes;
            let _e150 = n_2;
            let _e154 = noise(vec2<f32>((((_e138 * 3.8f) + (_e141 * 2.8f)) - (_e145.y * 0.05f)), (_e150 * 5f)));
            curtain = _e154;
            let _e156 = uv_5;
            let _e158 = height;
            let _e161 = fold;
            rise = ((_e156.y - _e158) + (0.13f * (_e161 - 0.5f)));
            let _e167 = rise;
            let _e169 = rise;
            let _e177 = rise;
            shape = (exp(((-(_e167) * _e169) * 42f)) * smoothstep(-0.06f, 0.03f, (_e177 + 0.03f)));
            let _e183 = x_14;
            let _e189 = spectrum((fract((_e183 * 0.3f)) * 0.7f));
            heard = _e189;
            let _e192 = n_2;
            let _e196 = global.iTimes;
            let _e201 = palette(((0.32f + (_e192 * 0.3f)) + (_e196.y * 0.01f)));
            tint = mix(_e201, vec3<f32>(0.15f, 0.95f, 0.5f), vec3(0.38f));
            let _e210 = c_1;
            let _e211 = tint;
            let _e212 = shape;
            let _e214 = curtain;
            let _e216 = curtain;
            let _e220 = global.iBands;
            let _e223 = global.iStyle;
            let _e228 = heard;
            let _e230 = heard;
            c_1 = (_e210 + ((((_e211 * _e212) * _e214) * _e216) * ((0.18f + ((0.75f * _e220.y) * _e223.x)) + ((0.65f * _e228) * _e230))));
        }
        continuing {
            let _e96 = i_2;
            i_2 = (_e96 + 1i);
        }
    }
    let _e237 = p_10;
    let _e243 = noise(vec2<f32>((_e237.x * 7f), 2f));
    let _e248 = p_10;
    let _e254 = noise(vec2<f32>((_e248.x * 7f), 2f));
    let _e257 = uv_5;
    ground = smoothstep((0.1f + (0.03f * _e243)), (0.085f + (0.03f * _e254)), _e257.y);
    let _e261 = c_1;
    let _e266 = ground;
    c_1 = mix(_e261, vec3<f32>(0.004f, 0.007f, 0.012f), vec3(_e266));
    let _e269 = c_1;
    return vec4<f32>(_e269.x, _e269.y, _e269.z, 1f);
}
