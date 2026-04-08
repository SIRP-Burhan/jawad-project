/** @type {import('next').NextConfig} */
const nextConfig = {
  // Standalone build → minimal node_modules + server.js for the runner stage.
  output: "standalone",
  reactStrictMode: true,

  // Disable the X-Powered-By header — saves a few bytes per response and
  // doesn't leak the framework version.
  poweredByHeader: false,

  // No source maps in production. They double the JS payload size and we
  // can't ship them to a closed local network anyway.
  productionBrowserSourceMaps: false,

  // Built-in Next.js gzip on responses served by `next start`.
  compress: true,

  // Proxy /api/* to the FastAPI backend so the frontend can keep using
  // the relative "/api" base URL it ships with by default. The backend
  // host/port can be overridden with BACKEND_URL at runtime.
  async rewrites() {
    const backend = process.env.BACKEND_URL || "http://127.0.0.1:8080";
    return [
      {
        source: "/api/:path*",
        destination: `${backend}/:path*`,
      },
    ];
  },
};

export default nextConfig;
