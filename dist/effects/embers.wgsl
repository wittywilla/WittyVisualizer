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
    let _e31 = p_11;
    let _e32 = at_1;
    let _e34 = size_1;
    c_1 = ((_e31 - _e32) / vec2(_e34));
    let _e40 = c_1;
    let _e41 = c_1;
    d = max(0f, (1f - dot(_e40, _e41)));
    let _e46 = tone_1;
    let _e47 = global.iTimes;
    let _e52 = palette((_e46 + (_e47.y * 0.02f)));
    let _e58 = glow_1;
    let _e60 = d;
    let _e62 = d;
    return ((((_e52 + vec3<f32>(0.25f, 0.15f, 0.05f)) * _e58) * _e60) * _e62);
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
    let _e23 = uv_5;
    let _e29 = prev((_e23 + vec2<f32>(0f, -0.0012f)));
    let _e33 = global.iStyle;
    old = (_e29.xyz * (0.74f + (0.08f * _e33.y)));
    let _e39 = old;
    let _e41 = palette(0.05f);
    let _e45 = uv_5;
    let _e50 = global.iBands;
    c_2 = max(_e39, (((_e41 * 0.03f) * (1f - _e45.y)) * (0.5f + _e50.x)));
    let _e56 = uv_5;
    let _e57 = centred(_e56);
    p_12 = _e57;
    loop {
        let _e61 = i_2;
        if !((_e61 < 110i)) {
            break;
        }
        {
            let _e68 = i_2;
            f_1 = (f32(_e68) * 9f);
            let _e74 = f_1;
            let _e77 = hash((_e74 * 0.91f));
            life = (1.5f + (_e77 * 1.5f));
            let _e82 = global.iTimes;
            let _e84 = life;
            let _e86 = f_1;
            let _e89 = hash((_e86 * 1.37f));
            run = ((_e82.x / _e84) + _e89);
            let _e92 = run;
            cycle = floor(_e92);
            let _e95 = run;
            u = fract(_e95);
            let _e98 = f_1;
            let _e99 = cycle;
            s_1 = (_e98 + (_e99 * 13.7f));
            let _e104 = s_1;
            let _e107 = hash((_e104 * 0.31f));
            let _e112 = global.iView;
            where_ = (((_e107 - 0.5f) * 1.2f) * _e112.z);
            let _e116 = s_1;
            let _e119 = hash((_e116 * 0.77f));
            let _e125 = global.iTimes;
            let _e129 = where_;
            ang = (((_e119 - 0.5f) * 1.1f) + (0.25f * sin(((_e125.y * 0.3f) + _e129))));
            let _e137 = s_1;
            let _e140 = hash((_e137 * 1.71f));
            speed = (1.1f + (1.5f * _e140));
            let _e144 = u;
            let _e145 = life;
            age_2 = (_e144 * _e145);
            let _e148 = where_;
            let _e152 = ang;
            let _e154 = ang;
            let _e157 = speed;
            let _e159 = age_2;
            let _e164 = age_2;
            let _e166 = age_2;
            at_2 = ((vec2<f32>(_e148, -1.05f) + ((vec2<f32>(sin(_e152), cos(_e154)) * _e157) * _e159)) - vec2<f32>(0f, ((0.62f * _e164) * _e166)));
            let _e172 = at_2;
            let _e175 = age_2;
            let _e178 = f_1;
            at_2.x = (_e172.x + (0.05f * sin(((_e175 * 3f) + _e178))));
            let _e183 = c_2;
            let _e184 = p_12;
            let _e185 = at_2;
            let _e188 = f_1;
            let _e191 = hash((_e188 * 3.3f));
            let _e195 = u;
            let _e199 = global.iBands;
            let _e204 = f_1;
            let _e207 = hash((_e204 * 0.17f));
            let _e210 = u;
            let _e214 = spark(_e184, _e185, (0.02f + (0.018f * _e191)), ((1f - _e195) * (0.4f + (0.9f * _e199.w))), ((_e207 * 0.35f) + (_e210 * 0.3f)));
            c_2 = (_e183 + _e214);
        }
        continuing {
            let _e65 = i_2;
            i_2 = (_e65 + 1i);
        }
    }
    loop {
        let _e218 = b_2;
        if !((_e218 < 4i)) {
            break;
        }
        {
            let _e225 = b_2;
            let _e227 = global.iParams[_e225];
            age_3 = _e227;
            let _e229 = age_3;
            if (_e229 > 4f) {
                continue;
            }
            let _e232 = global.iTimes;
            let _e234 = b_2;
            id = (_e232.w - f32(_e234));
            let _e238 = id;
            let _e241 = global.iStyle;
            let _e244 = hash(((_e238 * 3.17f) + _e241.z));
            let _e245 = id;
            let _e248 = global.iStyle;
            let _e251 = hash(((_e245 * 7.31f) + _e248.z));
            let _e257 = global.iView;
            centre = ((vec2<f32>(_e244, _e251) - vec2(0.5f)) * vec2<f32>((1.5f * _e257.z), 1.2f));
            let _e265 = age_3;
            slow = ((1f - exp((-(_e265) * 2.4f))) / 2.4f);
            let _e274 = age_3;
            let _e281 = global.iStyle;
            glow_2 = (exp((-(_e274) * 2.2f)) * (0.5f + (0.8f * _e281.x)));
            k = 0i;
            loop {
                let _e289 = k;
                if !((_e289 < 28i)) {
                    break;
                }
                {
                    let _e296 = k;
                    f_2 = (f32(_e296) * 7f);
                    let _e301 = f_2;
                    let _e304 = id;
                    let _e306 = hash(((_e301 * 1.13f) + _e304));
                    ang_1 = (_e306 * 6.2831855f);
                    let _e312 = f_2;
                    let _e315 = id;
                    let _e317 = hash(((_e312 * 2.11f) + _e315));
                    speed_1 = (0.35f + (1.25f * _e317));
                    let _e321 = centre;
                    let _e322 = ang_1;
                    let _e324 = ang_1;
                    let _e327 = speed_1;
                    let _e329 = slow;
                    let _e334 = age_3;
                    let _e336 = age_3;
                    at_3 = ((_e321 + ((vec2<f32>(cos(_e322), sin(_e324)) * _e327) * _e329)) - vec2<f32>(0f, ((0.3f * _e334) * _e336)));
                    let _e341 = c_2;
                    let _e342 = p_12;
                    let _e343 = at_3;
                    let _e346 = f_2;
                    let _e347 = hash(_e346);
                    let _e350 = glow_2;
                    let _e351 = id;
                    let _e354 = hash((_e351 * 0.61f));
                    let _e355 = age_3;
                    let _e359 = spark(_e342, _e343, (0.02f + (0.016f * _e347)), _e350, (_e354 + (_e355 * 0.15f)));
                    c_2 = (_e341 + _e359);
                }
                continuing {
                    let _e293 = k;
                    k = (_e293 + 1i);
                }
            }
        }
        continuing {
            let _e222 = b_2;
            b_2 = (_e222 + 1i);
        }
    }
    let _e361 = c_2;
    return vec4<f32>(_e361.x, _e361.y, _e361.z, 1f);
}
