#include <iostream>
#include <fstream>
#include <vector>
#include <complex>
#include <chrono>
#include <stdexcept>
#include <string>
#include <algorithm>
#include <cmath>
#include <iomanip>

double x(double f_s, double t) {
    return cos(M_PI * f_s * t) / 2 + sin(2 * M_PI * f_s * t) / 4 + cos(2 * sqrt(3) * M_PI * f_s * t) / 6;
}

std::complex<double> X_k(const std::vector<double>& samples, int k, int N) {
    std::complex<double> sum(0.0, 0.0);
    for (int n = 0; n < N; ++n) {
        double angle = - 2 * M_PI * k * n / N;
        sum += samples[n] * std::complex<double>(cos(angle), sin(angle));
    }
    return sum;
}

std::vector<double> periodogram(const std::vector<double>& samples) {
    int N = samples.size();
    int S_size = (int)((float)(N) / 2) + 1;
    std::vector<double> S(S_size);
    double standard = pow(N, 2);
    for (int k = 0; k < S_size; ++k) {
        std::complex<double> X_k_value = X_k(samples, k, N);
        S[k] = std::norm(X_k_value) / standard;
    }
    for (int k = 1; k < N / 2; ++k) {
        S[k] *= 2;
    }
    return S;
}

int main() {
    std::ofstream outfile("data/assignment3.dat");
    if (!outfile) {
        throw std::runtime_error("Cannot open data/assignment3.dat");
    }
    outfile << std::setprecision(17);
    double f = 10.0;
    int N = 256;
    std::vector<double> samples(N);
    std::vector<double> f_s = {f / 10, f / sqrt(14), f / sqrt(10)};
    for (double f_s_i : f_s) {
        for (int i = 0; i < N; ++i) {
            double t = static_cast<double>(i) / f;
            samples[i] = x(f_s_i, t);
        }
        outfile << "# f_s: " << f_s_i << std::endl;
        outfile << "# Index\tValue" << std::endl;
        for (int i = 0; i < N; ++i) {
            outfile << i << "\t" << samples[i] << std::endl;
        }
        std::vector<double> P = periodogram(samples);
        outfile << "\n\n# Index\tPeriodogram" << std::endl;
        for (int i = 0; i <= N / 2; ++i) {
            outfile << i << "\t" << P[i] << std::endl;
        }
        outfile << "\n\n";
    }
}
