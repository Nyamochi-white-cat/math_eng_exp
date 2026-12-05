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

std::vector<double> _load_data_6(int start_index) {
    // assignment6のデータを読み込むための関数
    // start_indexから256行のデータを読み込む
    std::vector<double> x;
    if (start_index < 0 || start_index > 392 - 256) {
        throw std::invalid_argument("start_index must be between 0 and 136");
    }
    std::string infilename = "materials/3.高速フーリエ変換/問題６ _氷期―間氷期サイクルの解析_/SPECMAPStack.tab";
    std::ifstream infile(infilename);
    if (!infile) {
        throw std::runtime_error("Input file does not exist");
    }
    std::string line;
    int skip_lines = 10 + start_index; // 読み飛ばす行数
    for (int i = 0; i < skip_lines; ++i) {
        std::getline(infile, line);
    }
    // インプットのデータ数392以下で最も大きい2のべき乗は256であるので、N=256とする
    double time, value;
    for (int i = 0; i < 256; ++i) {
        infile >> time >> value;
        x.push_back(value);
    }
    return x;
}



int main() {
    int N = 256;
    std::vector<NamedWindow> named_windows = {
        {"Rectangular", rectangular},
        {"Parzen", parzen}
    };
    for (int i = 0; i<= 136; i += 34) {
        std::string outfile_name = "data/assignment6_start" + std::to_string(i) + ".dat";
        std::ofstream outfile(outfile_name);
        if (!outfile) {
            throw std::runtime_error("Cannot open " + outfile_name);
        }
        for (NamedWindow nw : named_windows) {
            Window window = nw.window;
            std::vector<double> x = _load_data_6(i);
            outfile << "# N: " << N << ", Window: " << nw.name << std::endl;
                std::vector<double> samples(N);
            for (int i = 0; i < N; ++i) {
                samples[i] = x[i] * window(i, N);
            }
            std::vector<double> P = periodogram(samples, window);
            outfile << "\n\n# Index\tPeriodogram" << std::endl;
            for (int i = 0; i <= N / 2; ++i) {
                outfile << i << "\t" << P[i] << std::endl;
            }
        }
    }
    return 0;
}

