use std::fs::File;
use std::io::{self, BufWriter, Write};
use std::ops::{Add, Mul};

#[derive(Debug, PartialEq, Clone, Copy)]
struct Vec3 {
    x: f64,
    y: f64,
    z: f64,
}

impl Add for Vec3 {
    type Output = Self;

    fn add(self, other: Self) -> Self {
        Vec3 {
            x: self.x + other.x,
            y: self.y + other.y,
            z: self.z + other.z,
        }
    }
}

impl Mul<f64> for Vec3 {
    type Output = Self;

    fn mul(self, scalar: f64) -> Self {
        Vec3 {
            x: self.x * scalar,
            y: self.y * scalar,
            z: self.z * scalar,
        }
    }
}

fn lorenz(_t: f64, u: Vec3, sigma: f64, r: f64, b: f64) -> Vec3 {
    Vec3 {
        x: sigma * (u.y - u.x),
        y: u.x * (r - u.z) - u.y,
        z: u.x * u.y - b * u.z,
    }
}

fn lorenz_fe(t: f64, u: Vec3, dt: f64, sigma: f64, r: f64, b: f64) -> Vec3 {
    let du = lorenz(t, u, sigma, r, b);
    u + du * dt
}


fn lorenz_rk4(t: f64, u: Vec3, dt: f64, sigma: f64, r: f64, b: f64) -> Vec3 {
    let k1 = lorenz(t, u, sigma, r, b);
    let k2 = lorenz(t + dt / 2.0, u + k1 * (dt / 2.0), sigma, r, b);
    let k3 = lorenz(t + dt / 2.0, u + k2 * (dt / 2.0), sigma, r, b);
    let k4 = lorenz(t + dt, u + k3 * dt, sigma, r, b);

    u + (k1 + k2 * 2.0 + k3 * 2.0 + k4) * (dt / 6.0)
}

fn main() -> io::Result<()> {
    const OBSERVE_TIME: [f64; 3] = [15.0, 30.0, 60.0];
    const EPS_VALUES: [f64; 4] = [0.0, 0.1, 0.01, 0.001];
    let eps: f64 = 0.0;
    let u_0: Vec3 = Vec3 { x: 1.0 + eps, y: 0.0, z: 0.0 };


    let sigma: f64 = 10.0;
    let r: f64 = 28.0;
    let b: f64 = 8.0 / 3.0;
    let mut t: f64;
    let mut dt: f64;
    let mut u_fe: Vec3;
    let mut u_rk4: Vec3;

    // 1. eps = 0, t in [0, 100] の軌道データ（RK4, dt = 0.001, 0.01刻みで出力）
    {
        let traj_file = File::create("data/assignment7_traj.dat")?;
        let mut traj_writer = BufWriter::new(traj_file);
        writeln!(traj_writer, "# t\tx\ty\tz")?;
        let traj_dt = 0.001;
        let total_steps: usize = 100_000;
        let mut u = u_0;
        writeln!(traj_writer, "{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}", 0.0, u.x, u.y, u.z)?;
        for step in 1..=total_steps {
            let cur_t = (step - 1) as f64 * traj_dt;
            u = lorenz_rk4(cur_t, u, traj_dt, sigma, r, b);
            if step % 10 == 0 {
                let next_t = step as f64 * traj_dt;
                writeln!(traj_writer, "{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}", next_t, u.x, u.y, u.z)?;
            }
        }
        traj_writer.flush()?;
    }

    let file = File::create("data/assignment7.dat")?;
    let mut writer = BufWriter::new(file);
    writeln!(writer, "# method\teps\tdt\tt\tx\ty\tz")?;

    for i in 0..14 {
        u_fe = u_0;
        u_rk4 = u_0;
        dt = 0.01 * 2.0_f64.powi(-i);
        let mut step: usize = 0;
        t = 0.0;
        for &observe in &OBSERVE_TIME {
            let target_step: usize = (observe / dt).round() as usize;
            for _ in step..target_step {
                u_fe = lorenz_fe(t, u_fe, dt, sigma, r, b);
                u_rk4 = lorenz_rk4(t, u_rk4, dt, sigma, r, b);
                t += dt;
            }
            step = target_step;
            writeln!(writer, "fe\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}", eps, dt, observe, u_fe.x, u_fe.y, u_fe.z)?;
            writeln!(writer, "rk4\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}", eps, dt, observe, u_rk4.x, u_rk4.y, u_rk4.z)?;
        }
    }

    // 3. eps = 0, 0.1, 0.01, 0.001 の比較（RK4, dt = 0.0001, t in [0, 100]）
    dt = 0.0001;
    let eps_file = File::create("data/assignment7_eps.dat")?;
    let mut eps_writer = BufWriter::new(eps_file);
    writeln!(eps_writer, "# eps\tt\tx\ty\tz")?;
    for &eps in &EPS_VALUES {
        u_rk4 = Vec3 { x: 1.0 + eps, y: 0.0, z: 0.0 };
        let total_steps: usize = (100.0 / dt).round() as usize;
        writeln!(eps_writer, "{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}", eps, 0.0, u_rk4.x, u_rk4.y, u_rk4.z)?;
        for step in 1..=total_steps {
            let cur_t = (step - 1) as f64 * dt;
            u_rk4 = lorenz_rk4(cur_t, u_rk4, dt, sigma, r, b);
            if step % 100 == 0 {
                let next_t = step as f64 * dt;
                writeln!(eps_writer, "{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}", eps, next_t, u_rk4.x, u_rk4.y, u_rk4.z)?;
            }
            for &observe in &OBSERVE_TIME {
                let target_step: usize = (observe / dt).round() as usize;
                if step == target_step {
                    writeln!(writer, "rk4\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}", eps, dt, observe, u_rk4.x, u_rk4.y, u_rk4.z)?;
                }
            }
        }
    }
    eps_writer.flush()?;
    writer.flush()?;
    Ok(())
}
