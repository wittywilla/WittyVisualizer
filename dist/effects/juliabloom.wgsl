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
    let _e36 = lately(0.08f);
    let _e38 = global.iStyle;
    z = ((_e29 * _e31) * (1.13f - ((0.12f * _e36) * _e38.x)));
    let _e46 = global.iTimes;
    let _e55 = lately(0.35f);
    let _e59 = global.iStyle;
    angle = ((2.72f + (0.32f * sin((_e46.y * 0.11f)))) + ((0.025f * (_e55 - 0.5f)) * _e59.x));
    let _e65 = angle;
    let _e67 = angle;
    k = (0.7885f * vec2<f32>(cos(_e65), sin(_e67)));
    let _e74 = z;
    let _e75 = z;
    zz = dot(_e74, _e75);
    loop {
        let _e82 = i_2;
        if !((_e82 < 28i)) {
            break;
        }
        {
            let _e89 = z;
            let _e91 = z;
            let _e94 = z;
            let _e96 = z;
            let _e101 = z;
            let _e104 = z;
            let _e108 = k;
            z = (vec2<f32>(((_e89.x * _e91.x) - (_e94.y * _e96.y)), ((2f * _e101.x) * _e104.y)) + _e108);
            let _e110 = z;
            let _e111 = z;
            zz = dot(_e110, _e111);
            let _e113 = trap;
            let _e114 = z;
            let _e116 = z;
            trap = min(_e113, abs((_e114.x * _e116.y)));
            let _e121 = zz;
            if (_e121 > 64f) {
                break;
            }
            let _e124 = n_2;
            n_2 = (_e124 + 1f);
        }
        continuing {
            let _e86 = i_2;
            i_2 = (_e86 + 1i);
        }
    }
    let _e127 = n_2;
    if (_e127 >= 28f) {
        {
            let _e130 = trap;
            let _e133 = global.iTimes;
            let _e138 = palette(((_e130 * 3f) + (_e133.y * 0.02f)));
            let _e143 = trap;
            let _e147 = (_e138 * (0.2f + (0.5f * smoothstep(0.4f, 0f, _e143))));
            return vec4<f32>(_e147.x, _e147.y, _e147.z, 1f);
        }
    }
    let _e153 = n_2;
    let _e156 = zz;
    s_1 = ((_e153 + 1f) - (log((log(max(_e156, 1.01f)) * 0.5f)) / 0.6931472f));
    let _e168 = s_1;
    t_2 = (_e168 / 28f);
    let _e172 = t_2;
    let _e176 = global.iTimes;
    let _e181 = palette(((sqrt(_e172) * 2.6f) + (_e176.y * 0.025f)));
    let _e184 = t_2;
    c_1 = (_e181 * smoothstep(0.02f, 0.35f, _e184));
    let _e188 = c_1;
    let _e191 = t_2;
    c_1 = (_e188 * (1f + (0.6f * pow(_e191, 6f))));
    let _e197 = c_1;
    let _e200 = global.iStyle;
    let _e206 = min((_e197 * mix(1.18f, 1.25f, _e200.y)), vec3(1f));
    return vec4<f32>(_e206.x, _e206.y, _e206.z, 1f);
}
