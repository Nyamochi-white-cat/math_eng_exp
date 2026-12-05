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

double rectangular(int n, int N) {
    if (n < 0 || n >= N) {
        return 0.0;
    }
    return 1.0;
}

double parzen(int n, int N) {
    return 1 - abs((n - (N - 1) * 0.5) / ((N + 1) * 0.5));
}

double hann(int n, int N) {
    return 0.5 * (1 - cos(2 * M_PI * n / (N - 1)));
}

using Window = double(*)(int, int);

struct NamedWindow {
    const char* name;
    Window window;
};

double x(double f, double delta, double t) {
    return sin(2* M_PI * (f - delta) * t) + sin(2 * M_PI * (f + delta) * t);
}

std::complex<double> X_k(const std::vector<double>& samples, int k, int N) {
    std::complex<double> sum(0.0, 0.0);
    for (int n = 0; n < N; ++n) {
        double angle = - 2 * M_PI * k * n / N;
        sum += samples[n] * std::complex<double>(cos(angle), sin(angle));
    }
    return sum;
}

std::vector<double> periodogram(const std::vector<double>& samples, Window window) {
    int N = samples.size();
    int S_size = (int)((float)(N) / 2) + 1;
    std::vector<double> S(S_size);

    double standard = 0.0;
    for (int n = 0; n < N; ++n) {
        standard += pow(window(n, N), 2);
    }
    standard *= N;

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
    std::ofstream outfile("data/assignment4.dat");
    if (!outfile) {
        throw std::runtime_error("Cannot open data/assignment4.dat");
    }
    outfile << std::setprecision(17);
    double f = 10.0;
    std::vector<double> delta_values = {0.2, 0.1, 0.05};
    std::vector<int> N_values = {256, 512, 1024, 2048, 4096, 8192, 16384};
    std::vector<NamedWindow> named_windows = {
        {"Rectangular", rectangular},
        {"Parzen", parzen},
        {"Hann", hann}
    };
    for (double delta : delta_values) {
        for (int N : N_values) {
            for (NamedWindow nw : named_windows) {
                Window window = nw.window;
                outfile << "# delta: " << delta << ", N: " << N << ", Window: " << nw.name << std::endl;
                std::vector<double> samples(N);
                double sampling_f = 5 * f;
                for (int i = 0; i < N; ++i) {
                    double t = static_cast<double>(i) / sampling_f;
                    samples[i] = x(f, delta, t) * window(i, N);
                }
                outfile << "# Index\tValue" << std::endl;
                for (int i = 0; i < N; ++i) {
                    outfile << i << "\t" << samples[i] << std::endl;
                }
                std::vector<double> P = periodogram(samples, window);
                outfile << "\n\n# Index\tPeriodogram" << std::endl;
                for (int i = 0; i <= N / 2; ++i) {
                    outfile << i << "\t" << P[i] << std::endl;
                }
            }
        }
    }
    return 0;
}
