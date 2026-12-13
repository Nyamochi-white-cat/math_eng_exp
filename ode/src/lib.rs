pub fn ab2(f: impl Fn(f64, f64) -> f64, t: f64, u: f64, u_prev: f64, dt: f64) -> f64 {
    u + dt * (3.0 * f(t, u) - f(t - dt, u_prev)) / 2.0
}

pub fn pc2(f: impl Fn(f64, f64) -> f64, t: f64, u: f64, u_prev: f64, dt: f64) -> f64 {
    let u_star = ab2(&f, t, u, u_prev, dt); // Predictor step
    u + dt * (f(t, u) + f(t + dt, u_star)) / 2.0 // Corrector step
}

pub fn ab3(f: impl Fn(f64, f64) -> f64, t: f64, u: f64, u_prev: f64, u_prev2: f64, dt: f64) -> f64 {
    u + dt * (23.0 * f(t, u) - 16.0 * f(t - dt, u_prev) + 5.0 * f(t - 2.0 * dt, u_prev2)) / 12.0
}

pub fn fe(f: impl Fn(f64, f64) -> f64, t: f64, u: f64, dt: f64) -> f64 {
    u + dt * f(t, u)
}

pub fn h(f: impl Fn(f64, f64) -> f64, t: f64, u: f64, dt: f64) -> f64 {
    let u_star = u + dt * f(t, u);
    u + dt * (f(t, u) + f(t + dt, u_star)) / 2.0
}

pub fn rk4(f: impl Fn(f64, f64) -> f64, t: f64, u: f64, dt: f64) -> f64 {
    let f1 = f(t, u);
    let f2 = f(t + dt / 2.0, u + dt * f1 / 2.0);
    let f3 = f(t + dt / 2.0, u + dt * f2 / 2.0);
    let f4 = f(t + dt, u + dt * f3);
    u + dt * (f1 + 2.0 * f2 + 2.0 * f3 + f4) / 6.0
}
