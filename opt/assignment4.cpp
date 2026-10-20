#include <iostream>
#include <fstream>
#include <array>
#include <cmath>
#include <tuple>


double backtrack(std::function<double(std::array<double, 2>)> f, std::function<std::array<double, 2>(std::array<double, 2>)> df, std::array<double, 2> x, std::array<double, 2> d, double xi = 1e-4, double rho = 0.5, double t_init = 1.0) {
    double f_x = f(x);
    double xi_d_df = xi * (d[0] * df(x)[0] + d[1] * df(x)[1]);
    double t_k = t_init;
    std::array<double, 2> x_new = x;

    while (true) {
        for (int i = 0; i < 2; ++i) {
            x_new[i] = x[i] + t_k * d[i];
        }
        if (f(x_new) <= f_x + xi_d_df * t_k) {
            break;
        }
        t_k *= rho;
    }
    return t_k;
}

std::tuple<std::array<double, 2>, int> gradient_descent(std::function<double(std::array<double, 2>)> f, std::function<std::array<double, 2>(std::array<double, 2>)> df, std::array<double, 2> x0, double eps = 1e-6, int max_iter = 1e7) {
    std::array<double, 2> x = x0;
    std::array<double, 2> df_x = df(x);
    std::array<double, 2> d = {-df_x[0], -df_x[1]}; // 降下する方向
    double t_k;
    
    for (int iter = 0; iter <= max_iter; ++iter) {
        if (std::sqrt(std::pow(df_x[0], 2) + std::pow(df_x[1], 2)) < eps) {
            return make_tuple(x, iter);
        }
        t_k = backtrack(f, df, x, d);
        x = {x[0] + t_k * d[0], x[1] + t_k * d[1]};
        df_x = df(x);
        d = {-df_x[0], -df_x[1]};
    }
    throw std::runtime_error("Gradient descent did not converge within the maximum number of iterations.");
}

std::tuple<std::array<double, 2>, int> newton_method(std::function<double(std::array<double, 2>)> f, std::function<std::array<double, 2>(std::array<double, 2>)> df, std::function<std::array<std::array<double, 2>, 2>(std::array<double, 2>)> d2f, std::array<double, 2> x0, double eps = 1e-6, int max_iter = 1e7) {
    std::array<double, 2> x = x0;
    std::array<double, 2> df_x = df(x);
    std::array<std::array<double, 2>, 2> d2f_x = d2f(x);
    std::array<double, 2> d;
    double t_k, det;

    for (int iter = 0; iter <= max_iter; ++iter) {
        if (std::sqrt(std::pow(df_x[0], 2) + std::pow(df_x[1], 2)) < eps) {
            return make_tuple(x, iter);
        }
        det = d2f_x[0][0] * d2f_x[1][1] - d2f_x[0][1] * d2f_x[1][0];
        if (det == 0) {
            throw std::runtime_error("Hessian is singular. Newton's method fails.");
        }
        d[0] = (-df_x[0] * d2f_x[1][1] + df_x[1] * d2f_x[0][1]) / det;
        d[1] = (-df_x[1] * d2f_x[0][0] + df_x[0] * d2f_x[1][0]) / det;

        t_k = backtrack(f, df, x, d);
        x = {x[0] + t_k * d[0], x[1] + t_k * d[1]};
        df_x = df(x);
        d2f_x = d2f(x);
    }
    throw std::runtime_error("Newton's method did not converge within the maximum number of iterations.");
}

double f(std::array<double, 2> x) {
    return std::pow(x[0], 2) + std::exp(x[0]) + std::pow(x[1], 4) + std::pow(x[1], 2) - 2 * x[0] * x[1] + 3;
}

std::array<double, 2> df(std::array<double, 2> x) {
    return {2 * x[0] + std::exp(x[0]) - 2 * x[1], 4 * std::pow(x[1], 3) + 2 * x[1] - 2 * x[0]};
}

std::array<std::array<double, 2>, 2> d2f(std::array<double, 2> x) {
    return {{{2 + std::exp(x[0]), -2}, {-2, 12 * std::pow(x[1], 2) + 2}}};
}


int main() {
    std::ofstream output_file("data/assignment4.dat");
    if (!output_file.is_open()) {
        std::cerr << "Failed to open output file." << std::endl;
        return 1;
    }
    std::array<double, 2> initial_value = {1.0, 1.0};
    auto[gradient_optimal_x, gradient_iter] = gradient_descent(f, df, initial_value);
    double gradient_optimal_f = f(gradient_optimal_x);

    output_file << "method" << "\t" << "optimal_f" << "\t" << "optimal_x" << "\t" << "iter" << std::endl;
    output_file << "Gradient Descent" << "\t" << gradient_optimal_f << "\t" << gradient_optimal_x[0] << "," << gradient_optimal_x[1] << "\t" << gradient_iter << std::endl;

    std::tuple<std::array<double, 2>, int> newton_result = newton_method(f, df, d2f, initial_value);
    auto[newton_optimal_x, newton_iter] = newton_result;
    double newton_optimal_f = f(newton_optimal_x);

    output_file << "Newton's Method" << "\t" << newton_optimal_f << "\t" << newton_optimal_x[0] << "," << newton_optimal_x[1] << "\t" << newton_iter << std::endl;

    return 0;
}
