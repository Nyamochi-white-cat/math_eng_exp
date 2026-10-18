#include <iostream>
#include <fstream>
#include <Eigen/Dense>
#include <algorithm>
#include <chrono>
#include <cmath>
#include <stdexcept>
#include <string>
#include <tuple>
#include <vector>

// LU分解
// AをLU分解し、L, U, 置換行列πを返す
std::tuple<Eigen::MatrixXd, Eigen::MatrixXd, Eigen::PermutationMatrix<Eigen::Dynamic>> LU(const Eigen::MatrixXd& A, const Eigen::VectorXd& b) {
    const int n = A.rows();
    Eigen::MatrixXd U = A;
    Eigen::MatrixXd L = Eigen::MatrixXd::Identity(n, n);
    Eigen::PermutationMatrix<Eigen::Dynamic> pi(n);
    pi.setIdentity();

    for (int i = 0; i < n - 1; ++i) {
        Eigen::Index r, c;
        U.block(i, i, n - i, 1).cwiseAbs().maxCoeff(&r, &c);
        r += i;  // rはブロック内のインデックスであるためiを加算する
        double pivot = U(r, i);
        if (pivot == 0) {
            throw std::runtime_error("Matrix is not regular.");
        }
        if (r != i) {
            U.row(i).swap(U.row(r));
            L.block(r, 0, 1, i).swap(L.block(i, 0, 1, i));
            std::swap(pi.indices()(i), pi.indices()(r));
        }
        L.block(i + 1, i, n - i - 1, 1) = U.block(i + 1, i, n - i - 1, 1) / pivot;
        for (int j = i + 1; j < n; ++j) {
            U.row(j) -= L(j, i) * U.row(i);
        }
    }
    return std::make_tuple(L, U, pi);
}

std::tuple<double, Eigen::VectorXd> hybrid_power_method(const Eigen::MatrixXd& A, const Eigen::VectorXd& x_0, double eps = 1e-6, int max_iter = 1e7, double threshold = 1e-3) {
    int n = A.rows();
    double A_norm = A.norm();
    Eigen::VectorXd x_k = x_0;
    Eigen::VectorXd y_k;
    double sigma, diff;
    
    for (int iter = 0; iter < max_iter; ++iter) {
        y_k = A * x_k;
        
        // レイリー商により固有値の近似値を求め、
        // その近似値による固有方程式の相対誤差が閾値以下のときに逆反復法に切り替える <-生成AIによるアイデアを自分で実装した
        sigma = x_k.dot(y_k) / x_k.dot(x_k);
        diff = (y_k - sigma * x_k).norm() / A_norm;
        if (diff < threshold) {
            // 逆反復法に切り替える
            break;
        }
        x_k = y_k / y_k.norm();
    }
    
    // 逆反復法
    Eigen::MatrixXd shifted_A = A - sigma * Eigen::MatrixXd::Identity(n, n);
    Eigen::Index d;
    double mu_k;
    auto [L, U, pi] = LU(shifted_A, x_k);
    pi = pi.transpose();
    for (int iter = 0; iter < max_iter; ++iter) {

        y_k = pi * x_k; // 置換行列を適用
        for (int i = 0; i < n; ++i) {
            for (int j = 0; j < i; ++j) {
                y_k(i) -= L(i, j) * y_k(j);
            }
        }
        for (int i = n - 1; i >= 0; --i) {
            for (int j = i + 1; j < n; ++j) {
                y_k(i) -= U(i, j) * y_k(j);
            }
            y_k(i) /= U(i, i);
        }

        x_k.cwiseAbs2().maxCoeff(&d);
        mu_k = y_k(d) / x_k(d);
        double lambda = 1 / mu_k + sigma;
        x_k = y_k / y_k.norm();
        diff = (A * x_k - lambda * x_k).norm();
        if (diff < eps) {
            return std::make_tuple(lambda, x_k);
        }
    }
    throw std::runtime_error("Inverse iteration did not converge within the maximum number of iterations.");
}


int main() {
    std::vector<int> mat_sizes = {50, 100, 200, 400};
    double lambda_true;
    Eigen::VectorXd v_true;
    Eigen::Index d;
    
    for (int n : mat_sizes) {
        std::ofstream outfile("data/assignment5_" + std::to_string(n) + ".dat");
        outfile << "trial" << "\t" << "residual" << "\t" << "diff_lambda" << "\t" << "diff_v" << "\t" << "duration" << "\t" << std::endl;
        Eigen::VectorXd x_0 = Eigen::VectorXd::Ones(n) / std::sqrt(n); // The Anatomy of a Large-Scale Hypertextual Web Search Engine (1998), Sergey Brin and Lawrence Page, Stanford University, Computer Science Department, Technical Report, 1998.
        for (int i = 0; i < 100; i++) {
            Eigen::MatrixXd A = Eigen::MatrixXd::Random(n, n);
            A = (A + A.transpose()).eval(); // 実対称行列にする
            Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(A);
            es.eigenvalues().cwiseAbs().maxCoeff(&d);
            lambda_true = es.eigenvalues()(d);
            v_true = es.eigenvectors().col(d);

            auto start = std::chrono::high_resolution_clock::now();
            auto [lambda, v_lambda] = hybrid_power_method(A, x_0);
            auto end = std::chrono::high_resolution_clock::now();
            auto duration = std::chrono::duration_cast<std::chrono::microseconds>(end - start);

            double residual_norm = (A * v_lambda - lambda * v_lambda).norm();
            double diff_lambda = std::abs(lambda - lambda_true) / std::abs(lambda_true);
            double diff_v = std::min((v_true - v_lambda).norm() / v_true.norm(), (v_true + v_lambda).norm() / v_true.norm()); // 固有ベクトルの符号の任意性を考慮する
            outfile << i << "\t" << residual_norm << "\t" << diff_lambda << "\t" << diff_v << "\t" << duration.count() << "\t" << std::endl;
        }
        outfile.close();
    }
    return 0;
}
