use std::fs::File;
use std::io::{self, BufWriter, Write};
use ode::{pc2, h};

fn cn(_t: f64, u: f64, dt: f64, alpha: f64, beta: f64) -> f64 {
    ((2.0 - alpha * dt) * u + (2.0 * dt) * beta) / (2.0 + alpha * dt)
}

fn main() -> io::Result<()> {
    const PARAMS: &[(f64, f64)] = &[
        (1.0, 1.0),
        (0.5, 1.0),
        (10.0, 1.0),
        (1.0, -2.0),
        (1.0, 0.0)
    ];
    const DT_SCALES: &[f64] = &[4.0, 2.0, 1.0, 0.5, 0.25];
    const STEP_NUM: usize = 50;
    
    let file = File::create("data/assignment4.dat")?;
    let mut writer = BufWriter::new(file);
    writeln!(writer, "# alpha\tbeta\tdt\tstep\tu_cn\tu_h\tu_pc")?;
    let mut t: f64;
    let mut dt: f64;
    let mut u0: f64;
    let mut u1: f64;
    let mut u_cn: f64;
    let mut u_h: f64;
    let mut u_pc: f64;
    let mut u_pc_prev: f64;
    let mut tmp: f64;
    for &(alpha, beta) in PARAMS {
        let f = |_t: f64, u: f64| -alpha * u + beta;
        let exact_u = |t: f64| (-alpha * t).exp() + beta / alpha; // 厳密解。定常解から初期値を1だけずらすことにより誤差を観測しやすいようにする。
        u0 = exact_u(0.0);

        for &dt_scale in DT_SCALES {
            dt = 2.0 / alpha * dt_scale;
            u1 = exact_u(dt);
            t = 0.0;
            u_cn = u0;
            u_h = u0;
            u_pc = u1;
            u_pc_prev = u0;
            u_cn = cn(t, u_cn, dt, alpha, beta);
            u_h = h(&f, t, u_h, dt);
            t += dt;
            writeln!(writer, "{:.1}\t{:.1}\t{:.2}\t{}\t{:.6e}\t{:.6e}\t{:.6e}", alpha, beta, dt, 1, u_cn, u_h, u_pc)?;
            for step in 2..=STEP_NUM {
                u_cn = cn(t, u_cn, dt, alpha, beta);
                u_h = h(&f, t, u_h, dt);
                tmp = pc2(&f, t, u_pc, u_pc_prev, dt);
                u_pc_prev = u_pc;
                u_pc = tmp;
                t += dt;
                writeln!(writer, "{:.1}\t{:.1}\t{:.2}\t{}\t{:.6e}\t{:.6e}\t{:.6e}", alpha, beta, dt, step, u_cn, u_h, u_pc)?;
            }
        }
    }
    writer.flush()?;
    Ok(())
}
