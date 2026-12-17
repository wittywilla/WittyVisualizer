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
    let _e62 = d;
    let _e64 = d;
    return ((((_e54 + vec3<f32>(0.25f, 0.15f, 0.05f)) * _e60) * _e62) * _e64);
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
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
    let _e25 = uv_5;
    let _e31 = prev((_e25 + vec2<f32>(0f, -0.0012f)));
    let _e35 = global.iStyle;
    old = (_e31.xyz * (0.74f + (0.08f * _e35.y)));
    let _e41 = old;
    let _e43 = palette(0.05f);
    let _e47 = uv_5;
    let _e52 = global.iBands;
    c_2 = max(_e41, (((_e43 * 0.03f) * (1f - _e47.y)) * (0.5f + _e52.x)));
    let _e58 = uv_5;
    let _e59 = centred(_e58);
    p_12 = _e59;
    loop {
        let _e63 = i_2;
        if !((_e63 < 110i)) {
            break;
        }
        {
            let _e70 = i_2;
            f_1 = (f32(_e70) * 9f);
            let _e76 = f_1;
            let _e79 = hash((_e76 * 0.91f));
            life = (1.5f + (_e79 * 1.5f));
            let _e84 = global.iTimes;
            let _e86 = life;
            let _e88 = f_1;
            let _e91 = hash((_e88 * 1.37f));
            run = ((_e84.x / _e86) + _e91);
            let _e94 = run;
            cycle = floor(_e94);
            let _e97 = run;
            u = fract(_e97);
            let _e100 = f_1;
            let _e101 = cycle;
            s_1 = (_e100 + (_e101 * 13.7f));
            let _e106 = s_1;
            let _e109 = hash((_e106 * 0.31f));
            let _e114 = global.iView;
            where_ = (((_e109 - 0.5f) * 1.2f) * _e114.z);
            let _e118 = s_1;
            let _e121 = hash((_e118 * 0.77f));
            let _e127 = global.iTimes;
            let _e131 = where_;
            ang = (((_e121 - 0.5f) * 1.1f) + (0.25f * sin(((_e127.y * 0.3f) + _e131))));
            let _e139 = s_1;
            let _e142 = hash((_e139 * 1.71f));
            speed = (1.1f + (1.5f * _e142));
            let _e146 = u;
            let _e147 = life;
            age_2 = (_e146 * _e147);
            let _e150 = where_;
            let _e154 = ang;
            let _e156 = ang;
            let _e159 = speed;
            let _e161 = age_2;
            let _e166 = age_2;
            let _e168 = age_2;
            at_2 = ((vec2<f32>(_e150, -1.05f) + ((vec2<f32>(sin(_e154), cos(_e156)) * _e159) * _e161)) - vec2<f32>(0f, ((0.62f * _e166) * _e168)));
            let _e174 = at_2;
            let _e177 = age_2;
            let _e180 = f_1;
            at_2.x = (_e174.x + (0.05f * sin(((_e177 * 3f) + _e180))));
            let _e185 = c_2;
            let _e186 = p_12;
            let _e187 = at_2;
            let _e190 = f_1;
            let _e193 = hash((_e190 * 3.3f));
            let _e197 = u;
            let _e201 = global.iBands;
            let _e206 = f_1;
            let _e209 = hash((_e206 * 0.17f));
            let _e212 = u;
            let _e216 = spark(_e186, _e187, (0.02f + (0.018f * _e193)), ((1f - _e197) * (0.4f + (0.9f * _e201.w))), ((_e209 * 0.35f) + (_e212 * 0.3f)));
            c_2 = (_e185 + _e216);
        }
        continuing {
            let _e67 = i_2;
            i_2 = (_e67 + 1i);
        }
    }
    loop {
        let _e220 = b_2;
        if !((_e220 < 4i)) {
            break;
        }
        {
            let _e227 = b_2;
            let _e229 = global.iBeats[_e227];
            age_3 = _e229;
            let _e231 = age_3;
            if (_e231 > 4f) {
                continue;
            }
            let _e234 = global.iTimes;
            let _e236 = b_2;
            id = (_e234.w - f32(_e236));
            let _e240 = id;
            let _e243 = global.iStyle;
            let _e246 = hash(((_e240 * 3.17f) + _e243.z));
            let _e247 = id;
            let _e250 = global.iStyle;
            let _e253 = hash(((_e247 * 7.31f) + _e250.z));
            let _e259 = global.iView;
            centre = ((vec2<f32>(_e246, _e253) - vec2(0.5f)) * vec2<f32>((1.5f * _e259.z), 1.2f));
            let _e267 = age_3;
            slow = ((1f - exp((-(_e267) * 2.4f))) / 2.4f);
            let _e276 = age_3;
            let _e283 = global.iStyle;
            glow_2 = (exp((-(_e276) * 2.2f)) * (0.5f + (0.8f * _e283.x)));
            k = 0i;
            loop {
                let _e291 = k;
                if !((_e291 < 28i)) {
                    break;
                }
                {
                    let _e298 = k;
                    f_2 = (f32(_e298) * 7f);
                    let _e303 = f_2;
                    let _e306 = id;
                    let _e308 = hash(((_e303 * 1.13f) + _e306));
                    ang_1 = (_e308 * 6.2831855f);
                    let _e314 = f_2;
                    let _e317 = id;
                    let _e319 = hash(((_e314 * 2.11f) + _e317));
                    speed_1 = (0.35f + (1.25f * _e319));
                    let _e323 = centre;
                    let _e324 = ang_1;
                    let _e326 = ang_1;
                    let _e329 = speed_1;
                    let _e331 = slow;
                    let _e336 = age_3;
                    let _e338 = age_3;
                    at_3 = ((_e323 + ((vec2<f32>(cos(_e324), sin(_e326)) * _e329) * _e331)) - vec2<f32>(0f, ((0.3f * _e336) * _e338)));
                    let _e343 = c_2;
                    let _e344 = p_12;
                    let _e345 = at_3;
                    let _e348 = f_2;
                    let _e349 = hash(_e348);
                    let _e352 = glow_2;
                    let _e353 = id;
                    let _e356 = hash((_e353 * 0.61f));
                    let _e357 = age_3;
                    let _e361 = spark(_e344, _e345, (0.02f + (0.016f * _e349)), _e352, (_e356 + (_e357 * 0.15f)));
                    c_2 = (_e343 + _e361);
                }
                continuing {
                    let _e295 = k;
                    k = (_e295 + 1i);
                }
            }
        }
        continuing {
            let _e224 = b_2;
            b_2 = (_e224 + 1i);
        }
    }
    let _e363 = c_2;
    return vec4<f32>(_e363.x, _e363.y, _e363.z, 1f);
}
