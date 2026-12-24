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

fn spark(p_10: vec2<f32>, at: vec2<f32>, size: f32, glow: f32, tone: f32) -> vec3<f32> {
    var p_11: vec2<f32>;
    var at_1: vec2<f32>;
    var size_1: f32;
    var glow_1: f32;
    var tone_1: f32;
    var c_1: vec2<f32>;
    var d: f32;

    p_11 = p_10;
    at_1 = at;
    size_1 = size;
    glow_1 = glow;
    tone_1 = tone;
    let _e33 = p_11;
    let _e34 = at_1;
    let _e36 = size_1;
    c_1 = ((_e33 - _e34) / vec2(_e36));
    let _e42 = c_1;
    let _e43 = c_1;
    d = max(0f, (1f - dot(_e42, _e43)));
    let _e48 = tone_1;
    let _e49 = global.iTimes;
    let _e54 = palette((_e48 + (_e49.y * 0.02f)));
    let _e60 = glow_1;
    let _e64 = global.iStyle;
    let _e68 = d;
    let _e70 = d;
    return (((((_e54 + vec3<f32>(0.25f, 0.15f, 0.05f)) * _e60) * mix(0.9f, 0.62f, _e64.y)) * _e68) * _e70);
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var loud: f32;
    var old: vec3<f32>;
    var c_2: vec3<f32>;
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
    let _e57 = global.iStyle;
    let _e62 = uv_5;
    let _e67 = uv_5;
    let _e73 = loud;
    c_2 = max(_e52, ((((_e54 * mix(0.3f, 0.6f, _e57.y)) * (1f - _e62.y)) * (1f - _e67.y)) * (0.6f + (0.8f * _e73))));
    let _e79 = uv_5;
    let _e80 = centred(_e79);
    p_12 = _e80;
    loop {
        let _e84 = i_2;
        if !((_e84 < 110i)) {
            break;
        }
        {
            let _e91 = i_2;
            f_1 = (f32(_e91) * 9f);
            let _e97 = f_1;
            let _e100 = hash((_e97 * 0.91f));
            life = (1.5f + (_e100 * 1.5f));
            let _e105 = global.iTimes;
            let _e107 = life;
            let _e109 = f_1;
            let _e112 = hash((_e109 * 1.37f));
            run = ((_e105.x / _e107) + _e112);
            let _e115 = run;
            cycle = floor(_e115);
            let _e118 = run;
            u = fract(_e118);
            let _e121 = f_1;
            let _e122 = cycle;
            s_1 = (_e121 + (_e122 * 13.7f));
            let _e127 = s_1;
            let _e130 = hash((_e127 * 0.31f));
            let _e135 = global.iView;
            where_ = (((_e130 - 0.5f) * 1.2f) * _e135.z);
            let _e139 = s_1;
            let _e142 = hash((_e139 * 0.77f));
            let _e148 = global.iTimes;
            let _e152 = where_;
            ang = (((_e142 - 0.5f) * 1.1f) + (0.25f * sin(((_e148.y * 0.3f) + _e152))));
            let _e160 = s_1;
            let _e163 = hash((_e160 * 1.71f));
            speed = (1.1f + (1.5f * _e163));
            let _e167 = u;
            let _e168 = life;
            age_2 = (_e167 * _e168);
            let _e171 = where_;
            let _e175 = ang;
            let _e177 = ang;
            let _e180 = speed;
            let _e182 = age_2;
            let _e187 = age_2;
            let _e189 = age_2;
            at_2 = ((vec2<f32>(_e171, -1.05f) + ((vec2<f32>(sin(_e175), cos(_e177)) * _e180) * _e182)) - vec2<f32>(0f, ((0.62f * _e187) * _e189)));
            let _e195 = at_2;
            let _e198 = age_2;
            let _e201 = f_1;
            at_2.x = (_e195.x + (0.05f * sin(((_e198 * 3f) + _e201))));
            let _e206 = c_2;
            let _e207 = p_12;
            let _e208 = at_2;
            let _e211 = f_1;
            let _e214 = hash((_e211 * 3.3f));
            let _e218 = u;
            let _e222 = loud;
            let _e226 = f_1;
            let _e229 = hash((_e226 * 0.17f));
            let _e232 = u;
            let _e236 = spark(_e207, _e208, (0.02f + (0.018f * _e214)), ((1f - _e218) * (0.55f + (0.9f * _e222))), ((_e229 * 0.35f) + (_e232 * 0.3f)));
            c_2 = (_e206 + _e236);
        }
        continuing {
            let _e88 = i_2;
            i_2 = (_e88 + 1i);
        }
    }
    loop {
        let _e240 = b_2;
        if !((_e240 < 4i)) {
            break;
        }
        {
            let _e247 = b_2;
            let _e249 = global.iBeats[_e247];
            age_3 = _e249;
            let _e251 = age_3;
            if (_e251 > 4f) {
                continue;
            }
            let _e254 = global.iTimes;
            let _e256 = b_2;
            id = (_e254.w - f32(_e256));
            let _e260 = id;
            let _e263 = global.iStyle;
            let _e266 = hash(((_e260 * 3.17f) + _e263.z));
            let _e267 = id;
            let _e270 = global.iStyle;
            let _e273 = hash(((_e267 * 7.31f) + _e270.z));
            let _e279 = global.iView;
            centre = ((vec2<f32>(_e266, _e273) - vec2(0.5f)) * vec2<f32>((1.5f * _e279.z), 1.2f));
            let _e287 = age_3;
            slow = ((1f - exp((-(_e287) * 2.4f))) / 2.4f);
            let _e296 = age_3;
            let _e303 = global.iStyle;
            let _e310 = age_3;
            glow_2 = ((exp((-(_e296) * 1.8f)) * (0.4f + (0.65f * _e303.x))) * smoothstep(0f, 0.3f, _e310));
            k = 0i;
            loop {
                let _e316 = k;
                if !((_e316 < 28i)) {
                    break;
                }
                {
                    let _e323 = k;
                    f_2 = (f32(_e323) * 7f);
                    let _e328 = f_2;
                    let _e331 = id;
                    let _e333 = hash(((_e328 * 1.13f) + _e331));
                    ang_1 = (_e333 * 6.2831855f);
                    let _e339 = f_2;
                    let _e342 = id;
                    let _e344 = hash(((_e339 * 2.11f) + _e342));
                    speed_1 = (0.35f + (1.25f * _e344));
                    let _e348 = centre;
                    let _e349 = ang_1;
                    let _e351 = ang_1;
                    let _e354 = speed_1;
                    let _e356 = slow;
                    let _e361 = age_3;
                    let _e363 = age_3;
                    at_3 = ((_e348 + ((vec2<f32>(cos(_e349), sin(_e351)) * _e354) * _e356)) - vec2<f32>(0f, ((0.3f * _e361) * _e363)));
                    let _e368 = c_2;
                    let _e369 = p_12;
                    let _e370 = at_3;
                    let _e373 = f_2;
                    let _e374 = hash(_e373);
                    let _e377 = glow_2;
                    let _e378 = id;
                    let _e381 = hash((_e378 * 0.61f));
                    let _e382 = age_3;
                    let _e386 = spark(_e369, _e370, (0.02f + (0.016f * _e374)), _e377, (_e381 + (_e382 * 0.15f)));
                    c_2 = (_e368 + _e386);
                }
                continuing {
                    let _e320 = k;
                    k = (_e320 + 1i);
                }
            }
        }
        continuing {
            let _e244 = b_2;
            b_2 = (_e244 + 1i);
        }
    }
    let _e388 = c_2;
    let _e390 = c_2;
    let _e392 = c_2;
    let _e395 = c_2;
    let _e400 = (_e388 / vec3(max(1f, max(max(_e390.x, _e392.y), _e395.z))));
    return vec4<f32>(_e400.x, _e400.y, _e400.z, 1f);
}
