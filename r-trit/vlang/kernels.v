// No allocation by V. The R wrapper owns all buffers and checks dimensions.
module kernels

@[export: 'rv_digits']
pub fn digits(x &i32, out &f64, n i32) i32 {
    unsafe {
        for i in 0 .. n {
            d := x[i]
            if d < 0 || d > 26 { return 1 }
            out[i] = f64(d / 9 - 1)
            out[n+i] = f64((d / 3) % 3 - 1)
            out[2*n+i] = f64(d % 3 - 1)
        }
    }
    return 0
}

@[export: 'rv_counts']
pub fn counts(x &i32, out &i32, n i32, k i32) i32 {
    unsafe {
        for j in 0 .. k { out[j] = 0 }
        for i in 0 .. n {
            d := x[i]
            if d <= 0 || d > k { return 1 }
            out[d-1] += 1
        }
    }
    return 0
}

@[export: 'rv_rms']
pub fn rms(x &f64, out &f64, frames i32, width i32) i32 {
    unsafe {
        for i in 0 .. frames {
            mut acc := 0.0
            for j in 0 .. width {
                a := x[i*width+j]
                if C.isfinite(a) == 0 { return 1 }
                acc += a*a
            }
            out[i] = C.sqrt(acc/f64(width))
        }
    }
    return 0
}

#include <math.h>
fn C.isfinite(f64) i32
fn C.sqrt(f64) f64

@[export: 'rv_edit']
pub fn edit(a &i32, b &i32, scratch &i32, out &f64, n i32, m i32, pairs i32) {
    unsafe {
        for t in 0 .. pairs {
            for j in 0 .. m+1 {scratch[j] = j}
            for i in 0 .. n {
                mut diag := scratch[0]
                scratch[0] = i+1
                for j in 0 .. m {
                    up := scratch[j+1]
                    left := scratch[j]
                    inc := if a[t*n+i] == b[t*m+j] { 0 } else { 1 }
                    sub := diag+inc
                    ins_del := if left < up { left+1 } else { up+1 }
                    scratch[j+1] = if sub < ins_del { sub } else { ins_del }
                    diag = up
                }
            }
            out[t] = f64(scratch[m])/f64(n)
        }
    }
}
