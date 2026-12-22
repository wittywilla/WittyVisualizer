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
    let _e25 = global.iTimes;
    let _e29 = rot((_e25.y * 0.03f));
    let _e30 = uv_5;
    let _e31 = centred(_e30);
    let _e35 = global.iBands;
    let _e38 = global.iStyle;
    z = ((_e29 * _e31) * (1.15f - ((0.1f * _e35.x) * _e38.x)));
    let _e46 = global.iTimes;
    let _e54 = global.iBands;
    let _e56 = global.iBands;
    let _e60 = global.iStyle;
    angle = ((2.72f + (0.32f * sin((_e46.y * 0.11f)))) + ((0.03f * (_e54.y - _e56.z)) * _e60.x));
    let _e66 = angle;
    let _e68 = angle;
    k = (0.7885f * vec2<f32>(cos(_e66), sin(_e68)));
    let _e75 = z;
    let _e76 = z;
    zz = dot(_e75, _e76);
    loop {
        let _e83 = i_2;
        if !((_e83 < 28i)) {
            break;
        }
        {
            let _e90 = z;
            let _e92 = z;
            let _e95 = z;
            let _e97 = z;
            let _e102 = z;
            let _e105 = z;
            let _e109 = k;
            z = (vec2<f32>(((_e90.x * _e92.x) - (_e95.y * _e97.y)), ((2f * _e102.x) * _e105.y)) + _e109);
            let _e111 = z;
            let _e112 = z;
            zz = dot(_e111, _e112);
            let _e114 = trap;
            let _e115 = z;
            let _e117 = z;
            trap = min(_e114, abs((_e115.x * _e117.y)));
            let _e122 = zz;
            if (_e122 > 64f) {
                break;
            }
            let _e125 = n_2;
            n_2 = (_e125 + 1f);
        }
        continuing {
            let _e87 = i_2;
            i_2 = (_e87 + 1i);
        }
    }
    let _e128 = n_2;
    if (_e128 >= 28f) {
        {
            let _e131 = trap;
            let _e134 = global.iTimes;
            let _e139 = palette(((_e131 * 3f) + (_e134.y * 0.02f)));
            let _e144 = trap;
            let _e148 = (_e139 * (0.2f + (0.5f * smoothstep(0.4f, 0f, _e144))));
            return vec4<f32>(_e148.x, _e148.y, _e148.z, 1f);
        }
    }
    let _e154 = n_2;
    let _e157 = zz;
    s_1 = ((_e154 + 1f) - (log((log(max(_e157, 1.01f)) * 0.5f)) / 0.6931472f));
    let _e169 = s_1;
    t_2 = (_e169 / 28f);
    let _e173 = t_2;
    let _e177 = global.iTimes;
    let _e182 = global.iStyle;
    let _e187 = palette((((sqrt(_e173) * 2.6f) + (_e177.y * 0.025f)) + (_e182.w * 0.03f)));
    let _e190 = t_2;
    c_1 = (_e187 * smoothstep(0.02f, 0.35f, _e190));
    let _e194 = c_1;
    let _e199 = t_2;
    c_1 = (_e194 + ((vec3<f32>(1f, 0.95f, 0.85f) * pow(_e199, 6f)) * 0.6f));
    let _e206 = c_1;
    return vec4<f32>(_e206.x, _e206.y, _e206.z, 1f);
}
