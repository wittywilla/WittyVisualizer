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

fn spark(p_10: vec2<f32>, at: vec2<f32>, size: f32, glow: f32, tone: f32) -> vec3<f32> {
    var p_11: vec2<f32>;
    var at_1: vec2<f32>;
    var size_1: f32;
    var glow_1: f32;
    var tone_1: f32;
    var c_3: vec2<f32>;
    var d: f32;

    p_11 = p_10;
    at_1 = at;
    size_1 = size;
    glow_1 = glow;
    tone_1 = tone;
    let _e33 = p_11;
    let _e34 = at_1;
    let _e36 = size_1;
    c_3 = ((_e33 - _e34) / vec2(_e36));
    let _e42 = c_3;
    let _e43 = c_3;
    d = max(0f, (1f - dot(_e42, _e43)));
    let _e48 = tone_1;
    let _e49 = global.iTimes;
    let _e54 = palette((_e48 + (_e49.y * 0.02f)));
    let _e60 = rose((_e54 + vec3<f32>(0.25f, 0.15f, 0.05f)));
    let _e61 = glow_1;
    let _e65 = global.iStyle;
    let _e69 = d;
    let _e71 = d;
    return ((((_e60 * _e61) * mix(0.9f, 0.62f, _e65.y)) * _e69) * _e71);
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var loud: f32;
    var old: vec3<f32>;
    var c_4: vec3<f32>;
    var p_12: vec2<f32>;
    var i_2: i32 = 0i;
    var f_1: f32;
    var life: f32;
    var run: f32;
    var cycle: f32;
    var u: f32;
    var s_1: f32;
    var where_: f32;
    var ang: f32;
    var speed: f32;
    var age_2: f32;
    var at_2: vec2<f32>;
    var b_2: i32 = 0i;
    var age_3: f32;
    var id: f32;
    var centre: vec2<f32>;
    var slow: f32;
    var glow_2: f32;
    var k: i32;
    var f_2: f32;
    var ang_1: f32;
    var speed_1: f32;
    var at_3: vec2<f32>;

    uv_5 = uv_4;
    let _e26 = lately(0.15f);
    let _e28 = lately(0.4f);
    let _e31 = lately(0.65f);
    loud = (((_e26 + _e28) + _e31) / 3f);
    let _e36 = uv_5;
    let _e42 = prev((_e36 + vec2<f32>(0f, -0.0012f)));
    let _e46 = global.iStyle;
    old = (_e42.xyz * (0.74f + (0.08f * _e46.y)));
    let _e52 = old;
    let _e54 = palette(0.05f);
    let _e55 = rose(_e54);
    let _e58 = global.iStyle;
    let _e63 = uv_5;
    let _e68 = uv_5;
    let _e74 = loud;
    c_4 = max(_e52, ((((_e55 * mix(0.3f, 0.6f, _e58.y)) * (1f - _e63.y)) * (1f - _e68.y)) * (0.6f + (0.8f * _e74))));
    let _e80 = uv_5;
    let _e81 = centred(_e80);
    p_12 = _e81;
    loop {
        let _e85 = i_2;
        if !((_e85 < 110i)) {
            break;
        }
        {
            let _e92 = i_2;
            f_1 = (f32(_e92) * 9f);
            let _e98 = f_1;
            let _e101 = hash((_e98 * 0.91f));
            life = (1.5f + (_e101 * 1.5f));
            let _e106 = global.iTimes;
            let _e108 = life;
            let _e110 = f_1;
            let _e113 = hash((_e110 * 1.37f));
            run = ((_e106.x / _e108) + _e113);
            let _e116 = run;
            cycle = floor(_e116);
            let _e119 = run;
            u = fract(_e119);
            let _e122 = f_1;
            let _e123 = cycle;
            s_1 = (_e122 + (_e123 * 13.7f));
            let _e128 = s_1;
            let _e131 = hash((_e128 * 0.31f));
            let _e136 = global.iView;
            where_ = (((_e131 - 0.5f) * 1.2f) * _e136.z);
            let _e140 = s_1;
            let _e143 = hash((_e140 * 0.77f));
            let _e149 = global.iTimes;
            let _e153 = where_;
            ang = (((_e143 - 0.5f) * 1.1f) + (0.25f * sin(((_e149.y * 0.3f) + _e153))));
            let _e161 = s_1;
            let _e164 = hash((_e161 * 1.71f));
            speed = (1.1f + (1.5f * _e164));
            let _e168 = u;
            let _e169 = life;
            age_2 = (_e168 * _e169);
            let _e172 = where_;
            let _e176 = ang;
            let _e178 = ang;
            let _e181 = speed;
            let _e183 = age_2;
            let _e188 = age_2;
            let _e190 = age_2;
            at_2 = ((vec2<f32>(_e172, -1.05f) + ((vec2<f32>(sin(_e176), cos(_e178)) * _e181) * _e183)) - vec2<f32>(0f, ((0.62f * _e188) * _e190)));
            let _e196 = at_2;
            let _e199 = age_2;
            let _e202 = f_1;
            at_2.x = (_e196.x + (0.05f * sin(((_e199 * 3f) + _e202))));
            let _e207 = c_4;
            let _e208 = p_12;
            let _e209 = at_2;
            let _e212 = f_1;
            let _e215 = hash((_e212 * 3.3f));
            let _e219 = u;
            let _e223 = loud;
            let _e227 = f_1;
            let _e230 = hash((_e227 * 0.17f));
            let _e233 = u;
            let _e237 = spark(_e208, _e209, (0.02f + (0.018f * _e215)), ((1f - _e219) * (0.55f + (0.9f * _e223))), ((_e230 * 0.35f) + (_e233 * 0.3f)));
            c_4 = (_e207 + _e237);
        }
        continuing {
            let _e89 = i_2;
            i_2 = (_e89 + 1i);
        }
    }
    loop {
        let _e241 = b_2;
        if !((_e241 < 4i)) {
            break;
        }
        {
            let _e248 = b_2;
            let _e250 = global.iBeats[_e248];
            age_3 = _e250;
            let _e252 = age_3;
            if (_e252 > 4f) {
                continue;
            }
            let _e255 = global.iTimes;
            let _e257 = b_2;
            id = (_e255.w - f32(_e257));
            let _e261 = id;
            let _e264 = global.iStyle;
            let _e267 = hash(((_e261 * 3.17f) + _e264.z));
            let _e268 = id;
            let _e271 = global.iStyle;
            let _e274 = hash(((_e268 * 7.31f) + _e271.z));
            let _e280 = global.iView;
            centre = ((vec2<f32>(_e267, _e274) - vec2(0.5f)) * vec2<f32>((1.5f * _e280.z), 1.2f));
            let _e288 = age_3;
            slow = ((1f - exp((-(_e288) * 2.4f))) / 2.4f);
            let _e297 = age_3;
            let _e304 = global.iStyle;
            let _e311 = age_3;
            glow_2 = ((exp((-(_e297) * 1.8f)) * (0.4f + (0.65f * _e304.x))) * smoothstep(0f, 0.3f, _e311));
            k = 0i;
            loop {
                let _e317 = k;
                if !((_e317 < 28i)) {
                    break;
                }
                {
                    let _e324 = k;
                    f_2 = (f32(_e324) * 7f);
                    let _e329 = f_2;
                    let _e332 = id;
                    let _e334 = hash(((_e329 * 1.13f) + _e332));
                    ang_1 = (_e334 * 6.2831855f);
                    let _e340 = f_2;
                    let _e343 = id;
                    let _e345 = hash(((_e340 * 2.11f) + _e343));
                    speed_1 = (0.35f + (1.25f * _e345));
                    let _e349 = centre;
                    let _e350 = ang_1;
                    let _e352 = ang_1;
                    let _e355 = speed_1;
                    let _e357 = slow;
                    let _e362 = age_3;
                    let _e364 = age_3;
                    at_3 = ((_e349 + ((vec2<f32>(cos(_e350), sin(_e352)) * _e355) * _e357)) - vec2<f32>(0f, ((0.3f * _e362) * _e364)));
                    let _e369 = c_4;
                    let _e370 = p_12;
                    let _e371 = at_3;
                    let _e374 = f_2;
                    let _e375 = hash(_e374);
                    let _e378 = glow_2;
                    let _e379 = id;
                    let _e382 = hash((_e379 * 0.61f));
                    let _e383 = age_3;
                    let _e387 = spark(_e370, _e371, (0.02f + (0.016f * _e375)), _e378, (_e382 + (_e383 * 0.15f)));
                    c_4 = (_e369 + _e387);
                }
                continuing {
                    let _e321 = k;
                    k = (_e321 + 1i);
                }
            }
        }
        continuing {
            let _e245 = b_2;
            b_2 = (_e245 + 1i);
        }
    }
    let _e389 = c_4;
    let _e391 = c_4;
    let _e393 = c_4;
    let _e396 = c_4;
    let _e401 = (_e389 / vec3(max(1f, max(max(_e391.x, _e393.y), _e396.z))));
    return vec4<f32>(_e401.x, _e401.y, _e401.z, 1f);
}
