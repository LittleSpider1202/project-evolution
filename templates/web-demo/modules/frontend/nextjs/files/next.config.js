/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  // 把前端 /api/* 请求代理到后端，避免 CORS 在生产环境的复杂处理
  async rewrites() {
    return [
      {
        source: '/api/:path*',
        destination: 'http://localhost:{{BACKEND_PORT}}/api/:path*',
      },
    ];
  },
};

module.exports = nextConfig;
