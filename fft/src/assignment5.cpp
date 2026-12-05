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

using Window = double(*)(int, int);

struct NamedWindow {
    const char* name;
    Window window;
};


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
    std::ofstream outfile("data/assignment5.dat");
    if (!outfile) {
        throw std::runtime_error("Cannot open data/assignment5.dat");
    }

    std::vector<double> x;
    std::string infilename = "materials/3.高速フーリエ変換/問題５ _太陽表面の黒点に関するデータの解析__/SN_m_tot_V2.0.txt";
    std::ifstream infile(infilename);
    if (!infile) {
        throw std::runtime_error("Input file does not exist");
    }
    std::string line;
    while (std::getline(infile, line)) {
        std::istringstream iss(line);
        double v1, v2, v3, tgt, v5, v6;
        if (iss >> v1 >> v2 >> v3 >> tgt >> v5 >> v6) {
            x.push_back(tgt);
        }
    }

    // インプットの行数3264以下で最も大きい2のべき乗は2048であるので、N=2048とする
    int N = 2048;
    std::vector<double> x_N(x.begin(), x.begin() + N);
    std::vector<NamedWindow> named_windows = {
        {"Rectangular", rectangular},
        {"Parzen", parzen}
    };
    for (NamedWindow nw : named_windows) {
        Window window = nw.window;
        outfile << "# N: " << N << ", Window: " << nw.name << std::endl;
            std::vector<double> samples(N);
        for (int i = 0; i < N; ++i) {
            samples[i] = x_N[i] * window(i, N);
        }
        std::vector<double> P = periodogram(samples, window);
        outfile << "\n\n# Index\tPeriodogram" << std::endl;
        for (int i = 0; i <= N / 2; ++i) {
            outfile << i << "\t" << P[i] << std::endl;
        }
    }
    return 0;
}
