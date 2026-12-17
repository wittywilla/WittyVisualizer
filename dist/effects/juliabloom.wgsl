fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var z: vec2<f32>;
    var angle: f32;
    var k: vec2<f32>;
    var n_2: f32 = 0f;
    var zz: f32;
    var trap: f32 = 8f;
    var i_2: i32 = 0i;
    var s_1: f32;
    var t_2: f32;
    var c_1: vec3<f32>;

    uv_5 = uv_4;
    let _e23 = global.iTimes;
    let _e27 = rot((_e23.y * 0.03f));
    let _e28 = uv_5;
    let _e29 = centred(_e28);
    let _e33 = global.iBands;
    let _e36 = global.iStyle;
    z = ((_e27 * _e29) * (1.15f - ((0.1f * _e33.x) * _e36.x)));
    let _e44 = global.iTimes;
    let _e52 = global.iBands;
    let _e54 = global.iBands;
    let _e58 = global.iStyle;
    angle = ((2.72f + (0.32f * sin((_e44.y * 0.11f)))) + ((0.03f * (_e52.y - _e54.z)) * _e58.x));
    let _e64 = angle;
    let _e66 = angle;
    k = (0.7885f * vec2<f32>(cos(_e64), sin(_e66)));
    let _e73 = z;
    let _e74 = z;
    zz = dot(_e73, _e74);
    loop {
        let _e81 = i_2;
        if !((_e81 < 28i)) {
            break;
        }
        {
            let _e88 = z;
            let _e90 = z;
            let _e93 = z;
            let _e95 = z;
            let _e100 = z;
            let _e103 = z;
            let _e107 = k;
            z = (vec2<f32>(((_e88.x * _e90.x) - (_e93.y * _e95.y)), ((2f * _e100.x) * _e103.y)) + _e107);
            let _e109 = z;
            let _e110 = z;
            zz = dot(_e109, _e110);
            let _e112 = trap;
            let _e113 = z;
            let _e115 = z;
            trap = min(_e112, abs((_e113.x * _e115.y)));
            let _e120 = zz;
            if (_e120 > 64f) {
                break;
            }
            let _e123 = n_2;
            n_2 = (_e123 + 1f);
        }
        continuing {
            let _e85 = i_2;
            i_2 = (_e85 + 1i);
        }
    }
    let _e126 = n_2;
    if (_e126 >= 28f) {
        {
            let _e129 = trap;
            let _e132 = global.iTimes;
            let _e137 = palette(((_e129 * 3f) + (_e132.y * 0.02f)));
            let _e142 = trap;
            let _e146 = (_e137 * (0.2f + (0.5f * smoothstep(0.4f, 0f, _e142))));
            return vec4<f32>(_e146.x, _e146.y, _e146.z, 1f);
        }
    }
    let _e152 = n_2;
    let _e155 = zz;
    s_1 = ((_e152 + 1f) - (log((log(max(_e155, 1.01f)) * 0.5f)) / 0.6931472f));
    let _e167 = s_1;
    t_2 = (_e167 / 28f);
    let _e171 = t_2;
    let _e175 = global.iTimes;
    let _e180 = global.iStyle;
    let _e185 = palette((((sqrt(_e171) * 2.6f) + (_e175.y * 0.025f)) + (_e180.w * 0.03f)));
    let _e188 = t_2;
    c_1 = (_e185 * smoothstep(0.02f, 0.35f, _e188));
    let _e192 = c_1;
    let _e197 = t_2;
    c_1 = (_e192 + ((vec3<f32>(1f, 0.95f, 0.85f) * pow(_e197, 6f)) * 0.6f));
    let _e204 = c_1;
    return vec4<f32>(_e204.x, _e204.y, _e204.z, 1f);
}
