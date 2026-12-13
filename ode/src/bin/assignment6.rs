use std::fs::File;
use std::io::{self, BufWriter, Write};
use ode::fe;

fn diverging_f(_t: f64, u: f64) -> f64 {
    (u - 1.0) * u
}

fn exact_u(t: f64, u0: f64) -> f64 {
    let denom = u0 - (u0 - 1.0) * t.exp();
    if u0 > 1.0 && denom <= 0.0 {
        f64::NAN
    } else {
        u0 / denom
    }
}

fn arc_length_fe(f: impl Fn(f64, f64) -> f64, t: f64, u: f64, ds: f64) -> (f64, f64) {
    let f_tu: f64 = f(t, u);
    let norm: f64 = 1.0_f64.hypot(f_tu);
    let dt_ds: f64 = 1.0 / norm;
    let du_ds: f64 = f_tu / norm;
    (t + dt_ds * ds, u + du_ds * ds)
}

fn main() -> io::Result<()> {
    const U0_VALUES: &[f64] = &[-0.5, 0.0, 0.5, 1.0, 1.5, 2.0];
    const S_MAX: f64 = 10.0;
    const DS: f64 = 0.01;
    let step_n: usize = (S_MAX / DS) as usize;

    let file = File::create("data/assignment6.dat")?;
    let mut writer = BufWriter::new(file);
    writeln!(writer, "# u0\tstep\ts\tt\tu_computed\tu_exact\terror")?;

    for &u0 in U0_VALUES {
        let mut t = 0.0;
        let mut u = u0;
        let mut s = 0.0;
        let u_ex = exact_u(t, u0);
        writeln!(
            writer,
            "{:.1}\t{}\t{:.4}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}",
            u0,
            0,
            s,
            t,
            u,
            u_ex,
            (u - u_ex).abs()
        )?;

        for step in 1..=step_n {
            (t, u) = arc_length_fe(diverging_f, t, u, DS);
            s = step as f64 * DS;
            let u_ex = exact_u(t, u0);
            writeln!(
                writer,
                "{:.1}\t{}\t{:.4}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}",
                u0,
                step,
                s,
                t,
                u,
                u_ex,
                (u - u_ex).abs()
            )?;
        }
    }

    writer.flush()?;

    // 比較用（アンチパターン）: 通常の時間刻み dt による前進オイラー法
    const T_MAX: f64 = S_MAX;
    const DT: f64 = DS;
    let fe_step_n: usize = (T_MAX / DT) as usize;

    let fe_file: File = File::create("data/assignment6_fe.dat")?;
    let mut fe_writer: BufWriter<File> = BufWriter::new(fe_file);
    writeln!(fe_writer, "# u0\tstep\tt\tu_computed\tu_exact\terror")?;

    for &u0 in U0_VALUES {
        let mut t = 0.0;
        let mut u = u0;
        let u_ex = exact_u(t, u0);
        writeln!(
            fe_writer,
            "{:.1}\t{}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}",
            u0,
            0,
            t,
            u,
            u_ex,
            (u - u_ex).abs()
        )?;

        for step in 1..=fe_step_n {
            u = fe(diverging_f, t, u, DT);
            t = step as f64 * DT;
            let u_ex = exact_u(t, u0);
            writeln!(
                fe_writer,
                "{:.1}\t{}\t{:.6e}\t{:.6e}\t{:.6e}\t{:.6e}",
                u0,
                step,
                t,
                u,
                u_ex,
                (u - u_ex).abs()
            )?;
            if !u.is_finite() {
                break;
            }
        }
    }

    fe_writer.flush()?;
    Ok(())
}
