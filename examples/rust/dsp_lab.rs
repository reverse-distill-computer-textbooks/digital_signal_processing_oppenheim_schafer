//! Selected complex DFT bins of real samples.
use std::f64::consts::TAU;

fn angle(samples: &[f64], k: usize) -> Result<f64, &'static str> {
    if k >= samples.len() {
        return Err("need a nonempty block and 0 <= k < N");
    }
    Ok(TAU * k as f64 / samples.len() as f64)
}

pub fn direct_bin(samples: &[f64], k: usize) -> Result<(f64, f64), &'static str> {
    let w = angle(samples, k)?;
    let mut re = 0.0;
    let mut im = 0.0;
    for (n, x) in samples.iter().enumerate() {
        let (s, c) = (-w * n as f64).sin_cos();
        re += x * c;
        im += x * s;
    }
    Ok((re, im))
}

pub fn goertzel_bin(samples: &[f64], k: usize) -> Result<(f64, f64), &'static str> {
    let w = angle(samples, k)?;
    if k == 0 {
        return Ok((samples.iter().sum(), 0.0));
    }
    if samples.len() % 2 == 0 && k == samples.len() / 2 {
        let re = samples
            .iter()
            .enumerate()
            .map(|(n, &x)| if n % 2 == 0 { x } else { -x })
            .sum();
        return Ok((re, 0.0));
    }
    let (s, c) = w.sin_cos();
    let (mut latest, mut previous) = (0.0, 0.0);
    for &x in samples {
        (latest, previous) = (x + 2.0 * c * latest - previous, latest);
    }
    // The raw resonator's final output has one extra sample of delay
    // relative to the DFT convention. Correct it at the integer grid.
    Ok((c * latest - previous, s * latest))
}

fn main() {
    let samples = [2.0, -1.0, 0.0, 3.0];
    let clean = |x: f64| if x.abs() < 5e-10 { 0.0 } else { x };
    for k in 0..samples.len() {
        let (re, im) = goertzel_bin(&samples, k).unwrap();
        println!("k={k}: {:.6} {:+.6}j", clean(re), clean(im));
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn all_small_ternary_blocks() {
        let mut cases = 0;
        for n in 1..=7 {
            for mut digits in 0..3_usize.pow(n as u32) {
                let block: Vec<_> = (0..n).map(|_| {
                    let x = (digits % 3) as f64 - 1.0;
                    digits /= 3;
                    x
                }).collect();
                for k in 0..n {
                    let (a, b) = goertzel_bin(&block, k).unwrap();
                    let (c, d) = direct_bin(&block, k).unwrap();
                    assert!((a-c).hypot(b-d) <= 1e-10, "{block:?}, bin {k}");
                    cases += 1;
                }
            }
        }
        assert_eq!(cases, 21324);
    }

    #[test]
    fn delay_phase_and_scope() {
        let (re, im) = goertzel_bin(&[0.0, 1.0, 0.0, 0.0], 1).unwrap();
        assert!(re.abs() < 1e-12 && (im + 1.0).abs() < 1e-12);
        assert_eq!(goertzel_bin(&[2.0, -1.0], 1), Ok((3.0, 0.0)));
        assert!(goertzel_bin(&[], 0).is_err());
        assert!(direct_bin(&[1.0], 1).is_err());
    }
}
