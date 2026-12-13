use std::fs::File;
use std::io::{self, BufWriter, Write};

fn explicit_multistep(f: impl Fn(f64, f64) -> f64, t: f64, u: f64, u_prev: f64, dt: f64) -> f64 {
    u_prev + 2.0 * dt * f(t, u)
} 

fn exact_u(t: f64) -> f64 {
    0.5 * (-2.0 * t).exp() + 0.5
}

fn f(_t: f64, u: f64) -> f64 {
    -2.0 * u + 1.0
}

fn main() -> io::Result<()> {
    const T_MAX: f64 = 10.0;

    let file = File::create("data/assignment5.dat")?;
    let mut writer = BufWriter::new(file);
    writeln!(writer, "# dt\tstep\tt\tu_computed\tu_exact\terror")?;
    let u0 = exact_u(0.0);
    for &dt in &[0.1, 0.05, 0.025, 0.0125] {
        let step_n = (T_MAX / dt).round() as usize;
        let u1 = exact_u(dt);
        let mut t = dt;
        let mut u = u1;
        let mut u_prev = u0;
        writeln!(
            writer,
            "{:.4}\t{}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}",
            dt,
            0,
            0.0,
            u0,
            u0,
            0.0
        )?;
        writeln!(
            writer,
            "{:.4}\t{}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}",
            dt,
            1,
            t,
            u,
            exact_u(t),
            (u - exact_u(t)).abs()
        )?;
        for step in 2..=step_n {
            let tmp = explicit_multistep(f, t, u, u_prev, dt);
            u_prev = u;
            u = tmp;
            t = step as f64 * dt;
            writeln!(
                writer,
                "{:.4}\t{}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}",
                dt,
                step,
                t,
                u,
                exact_u(t),
                (u - exact_u(t)).abs()
            )?;
        }
    }
    writer.flush()?;
    Ok(())
}
