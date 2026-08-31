import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  output: "standalone",
  outputFileTracingRoot: process.cwd(),
  serverExternalPackages: ["pdfkit"],
  outputFileTracingIncludes: {
    "/api/estimates/*": [
      "./node_modules/pdfkit/package.json",
      "./node_modules/pdfkit/js/data/**/*",
      "./node_modules/pdfkit/js/standard-fonts/**/*",
      "./node_modules/dejavu-fonts-ttf/ttf/**/*",
    ],
  },
};

export default nextConfig;
