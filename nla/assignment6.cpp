#include <iostream>
#include <fstream>
#include <Eigen/Dense>
#include <stdexcept>
#include <vector>
#include <tuple>
#include <algorithm>
#include <chrono>
#include <cmath>


// QR分解をし、行列Q,Rを返す関数
std::tuple<Eigen::MatrixXd, Eigen::MatrixXd> QR_decomposition(const Eigen::MatrixXd& A) {
    const int n = A.rows();
    std::vector<std::vector<Eigen::VectorXd>> b(n, std::vector<Eigen::VectorXd>(n));
    Eigen::MatrixXd Q = Eigen::MatrixXd::Zero(n, n);
    Eigen::MatrixXd R = Eigen::MatrixXd::Zero(n, n);
    for (int j = 0; j < n; ++j) {
        b[0][j] = A.col(j);
        for (int i = 0; i < j; ++i) {
            R(i, j) = Q.col(i).dot(b[i][j]);
            b[i+1][j] = b[i][j] - R(i, j) * Q.col(i);
        }
        R(j, j) = b[j][j].norm();
        Q.col(j) = b[j][j] / R(j,j);
    }
    return std::make_tuple(Q, R);
}

// QR法の実装
std::tuple<Eigen::VectorXd, int> QR_method(const Eigen::MatrixXd& A, double eps = 1e-6, int max_iter = 1e7) {
    const int n = A.rows();
    Eigen::MatrixXd A_k = A;

    for (int iter = 0; iter <= max_iter; ++iter) {
        double max_conv = 0.0;
        // 収束判定
        for (int i = 1; i < n; ++i) {
            const double row_conv =
                A_k.block(i, 0, 1, i).cwiseAbs().maxCoeff() / std::abs(A_k(i, i));
            max_conv = std::max(max_conv, row_conv);
        }
        if (max_conv < eps) {
            return std::make_tuple(Eigen::VectorXd(A_k.diagonal()), iter);
        }
        if (iter == max_iter) break;

        // QR分解
        auto[Q_k, R_k] = QR_decomposition(A_k);

        A_k = R_k * Q_k;
    }
    throw std::runtime_error("QR method did not converge within the maximum number of iterations.");
}


int main() {
    std::vector<int> mat_sizes = {10, 20, 40, 80};
    const int max_iter = 10000000;
    Eigen::VectorXd lambdas_true;
    Eigen::MatrixXd eigenvectors;

    for (int n : mat_sizes) {
        std::ofstream outfile("data/assignment6_" + std::to_string(n) + ".dat");
        outfile << "trial" << "\t" << "residual" << "\t" << "diff_lambda" << "\t" << "duration" << "\t" << "iterations" << std::endl;
        for (int i = 0; i < 100; i++) {
            Eigen::MatrixXd A = Eigen::MatrixXd::Random(n, n);
            A = (A + A.transpose()).eval(); // 実対称行列にする
            Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(A);
            lambdas_true = es.eigenvalues();
            eigenvectors = es.eigenvectors();

            auto start = std::chrono::high_resolution_clock::now();
            Eigen::VectorXd lambdas;
            int iter;
            try {
                std::tie(lambdas, iter) = QR_method(A, 1e-6, max_iter);
            } catch (const std::runtime_error& e) {
                auto end = std::chrono::high_resolution_clock::now();
                auto duration = std::chrono::duration_cast<std::chrono::microseconds>(end - start);
                std::cerr << "n=" << n << ", trial=" << i << ": " << e.what() << std::endl;
                outfile << i << "\tnan\tnan\t" << duration.count() << "\t" << max_iter << "\n";
                continue;
            }
            auto end = std::chrono::high_resolution_clock::now();
            auto duration = std::chrono::duration_cast<std::chrono::microseconds>(end - start);

            // 昇順に並べ替える
            std::sort(lambdas.data(), lambdas.data() + lambdas.size());

            double max_residual_norm = 0.0;
            double max_diff_lambda = 0.0;
            for (int j = 0; j < n; j++) {
                const Eigen::VectorXd v = eigenvectors.col(j);
                max_residual_norm = std::max(
                    max_residual_norm,
                    (A * v - lambdas(j) * v).norm()
                );
                max_diff_lambda = std::max(
                    max_diff_lambda,
                    std::abs(lambdas_true(j) - lambdas(j)) / std::abs(lambdas_true(j))
                );
            }
            outfile << i << "\t" << max_residual_norm << "\t" << max_diff_lambda
                    << "\t" << duration.count() << "\t" << iter << "\n";
        }
        outfile.close();
    }
    return 0;
}
