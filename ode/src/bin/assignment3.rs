use std::fs::File;
use std::io::{self, BufWriter, Write};
use ode::{ab2, ab3, fe, h, rk4};

fn f(_t: f64, u: f64) -> f64 {
    u
}

fn main() -> io::Result<()> {
    
    let u0 = 1.0;
    let file = File::create("data/assignment3.dat")?;
    let mut writer = BufWriter::new(file);
    let exact_u1 = (1.0_f64).exp();
    writeln!(writer, "# i\tAB2\tAB2_error\tAB3\tAB3_error\tFE\tFE_error\tH\tH_error\tRK4\tRK4_error")?;
    
    for i in 1..11 {
        let step_num = 2_i32.pow(i);
        let dt = 1.0 / step_num as f64;

        let u1 = dt.exp();
        let u2 = (2.0 * dt).exp();

        let mut t = 0.0;
        let mut u_fe = u0;
        let mut u_h = u0;
        let mut u_rk4 = u0;
        
        for _ in 0..step_num {
            u_fe = fe(f, t, u_fe, dt);
            u_h = h(f, t, u_h, dt);
            u_rk4 = rk4(f, t, u_rk4, dt);
            t += dt;
        }
        
        t = dt;
        let mut u_ab2 = u1;
        let mut u_ab2_prev = u0;
        let mut tmp: f64;
        for _ in 1..step_num {
            tmp = ab2(f, t, u_ab2, u_ab2_prev, dt);
            u_ab2_prev = u_ab2;
            u_ab2 = tmp;
            t += dt;
        }
        
        t = 2.0 * dt;
        let mut u_ab3 = u2;
        let mut u_ab3_prev = u1;
        let mut u_ab3_prev2 = u0;
        let mut tmp: f64;
        for _ in 2..step_num {
            tmp = ab3(f, t, u_ab3, u_ab3_prev, u_ab3_prev2, dt);
            u_ab3_prev2 = u_ab3_prev;
            u_ab3_prev = u_ab3;
            u_ab3 = tmp;
            t += dt;
        }

        writeln!(
            writer,
            "{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}",
            i,
            u_ab2,
            (u_ab2 - exact_u1).abs(),
            u_ab3,
            (u_ab3 - exact_u1).abs(),
            u_fe,
            (u_fe - exact_u1).abs(),
            u_h,
            (u_h - exact_u1).abs(),
            u_rk4,
            (u_rk4 - exact_u1).abs()
        )?;
    }
    writer.flush()?;
    Ok(())
}
