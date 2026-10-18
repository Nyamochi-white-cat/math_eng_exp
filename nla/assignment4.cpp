#include <iostream>
#include <fstream>
#include <Eigen/Dense>
#include <stdexcept>

std::tuple<double, Eigen::VectorXd, int> power_method(const Eigen::MatrixXd& A, const Eigen::VectorXd& x_0, double eps = 1e-6, int max_iter = 1e7) {
    Eigen::VectorXd x_k = x_0;
    Eigen::VectorXd y_k;
    Eigen::Index d;
    double mu_k, diff;
    double mu_prev = 0.0;

    for (int iter = 0; iter < max_iter; ++iter) {
        x_k.cwiseAbs().maxCoeff(&d);
        y_k = A * x_k;
        mu_k = y_k(d) / x_k(d);

        diff = std::abs(mu_k - mu_prev);
        if (diff < eps) {
            return std::make_tuple(mu_k, x_k, iter);
        }
        mu_prev = mu_k;
        x_k = y_k / y_k.norm();
    }
    throw std::runtime_error("Power method did not converge within the maximum number of iterations.");
}


int main() {
    std::vector<int> mat_sizes = {50, 100, 200, 400};
    double lambda_true;
    Eigen::VectorXd v_true;
    Eigen::Index d;
    
    for (int n : mat_sizes) {
        std::ofstream outfile("data/assignment4_" + std::to_string(n) + ".dat");
        outfile << "trial" << "\t" << "residual" << "\t" << "diff_lambda" << "\t" << "diff_v" << "\t" << "duration" << "\t" << "iter" << std::endl;
        Eigen::VectorXd x_0 = Eigen::VectorXd::Ones(n) / std::sqrt(n); // The Anatomy of a Large-Scale Hypertextual Web Search Engine (1998), Sergey Brin and Lawrence Page, Stanford University, Computer Science Department, Technical Report, 1998.
        for (int i = 0; i < 100; i++) {
            Eigen::MatrixXd A = Eigen::MatrixXd::Random(n, n);
            A = (A + A.transpose()).eval(); // 実対称行列にする
            Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(A);
            es.eigenvalues().cwiseAbs().maxCoeff(&d);
            lambda_true = es.eigenvalues()(d);
            v_true = es.eigenvectors().col(d);

            auto start = std::chrono::high_resolution_clock::now();
            auto [lambda, v_lambda, iter] = power_method(A, x_0);
            auto end = std::chrono::high_resolution_clock::now();
            auto duration = std::chrono::duration_cast<std::chrono::microseconds>(end - start);

            double residual_norm = (A * v_lambda - lambda * v_lambda).norm();
            double diff_lambda = std::abs(lambda - lambda_true) / std::abs(lambda_true);
            double diff_v = std::min((v_true - v_lambda).norm() / v_true.norm(), (v_true + v_lambda).norm() / v_true.norm()); // 固有ベクトルの符号の任意性を考慮する
            outfile << i << "\t" << residual_norm << "\t" << diff_lambda << "\t" << diff_v << "\t" << duration.count() << "\t" << iter << std::endl;
        }
        outfile.close();
    }
    return 0;
}
