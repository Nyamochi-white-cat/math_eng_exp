#include <iostream>
#include <fstream>
#include <vector>
#include <complex>
#include <chrono>
#include <stdexcept>
#include <string>
#include <algorithm>
#include <iomanip>
#include <cmath>


std::vector<std::complex<double>> dft(const std::vector<std::complex<double>>& x) {
    int N = x.size();
    std::vector<std::complex<double>> X(N);
    for (int k = 0; k < N; ++k) {
        for (int n = 0; n < N; ++n) {
            double angle = -2.0 * M_PI * k * n / N;
            X[k] += x[n] * std::complex<double>(cos(angle), sin(angle));
        }
    }
    return X;
}

std::vector<std::complex<double>> fft(const std::vector<std::complex<double>>& x) {
    auto W = [](int n, int k) {
        double angle = -2.0 * M_PI * k / n;
        return std::complex<double>(cos(angle), sin(angle));
    };
    int N = x.size();
    if (N <= 1) return x;
    for (int i = N; i > 1; i /= 2) {
       if (i % 2 != 0) {
            throw std::runtime_error("Input size must be a power of 2.");
        }
    }
    std::vector<std::complex<double>> X(N);
    for (int i = 0; i < N; ++i) {
        int j = 0;
        for (int bit = 0; bit < log2(N); bit++) {
            j = (j << 1) | ((i >> bit) & 1);
        }
        X[j] = x[i];
    }
    for (int size_X = 1; size_X < N; size_X *= 2) {
        for (int k = 0; k < N; k += 2 * size_X) {
            for (int j = 0; j < size_X; ++j) {
                std::complex<double> t = W(2 * size_X, j) * X[k + j + size_X];
                X[k + j + size_X] = X[k + j] - t;
                X[k + j] = X[k + j] + t;
            }
        }
    }
    return X;
}

int main() {
    std::ofstream outfile("data/assignment2.dat");
    if (!outfile) {
        throw std::runtime_error("Cannot open data/assignment2.dat");
    }
    outfile << std::setprecision(17);
    outfile << "trial";
    for (int k = 0; k < 8; ++k) {
        outfile << "\tfft_X" << k;
    }
    outfile << "\tfft_duration_us\tmax_abs_error\n";

    const double sqrt2 = std::sqrt(2.0);
    const std::vector<std::complex<double>> X_exact = {
        {4.0, 0.0}, {1.0, -(1.0 + sqrt2)}, {0.0, 0.0}, {1.0, -(sqrt2 - 1.0)},
        {0.0, 0.0}, {1.0, sqrt2 - 1.0}, {0.0, 0.0}, {1.0, 1.0 + sqrt2}
    };

    for (int i = 0; i < 100; i++) {
        std::vector<std::complex<double>> x = {
            {1.0, 0.0}, {1.0, 0.0}, {1.0, 0.0}, {1.0, 0.0},
            {0.0, 0.0}, {0.0, 0.0}, {0.0, 0.0}, {0.0, 0.0}
        };

        auto start_fft = std::chrono::steady_clock::now();
        auto X_fft = fft(x);
        auto end_fft = std::chrono::steady_clock::now();
        auto fft_duration = std::chrono::duration<double, std::micro>(end_fft - start_fft);

        double max_abs_error = 0.0;
        for (std::size_t k = 0; k < x.size(); ++k) {
            max_abs_error = std::max(max_abs_error, std::abs(X_fft[k] - X_exact[k]));
        }

        outfile << i + 1;
        for (const auto& value : X_fft) {
            outfile << "\t" << value.real() << "," << value.imag();
        }
        outfile << "\t" << fft_duration.count() << "\t" << max_abs_error << '\n';
    }
    outfile.close();
    return 0;
}
