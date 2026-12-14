import { serverEnvironment } from '../lib/environment/server';
const testEnvironment = serverEnvironment() === 'test';
import type { Metadata, Viewport } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import "./globals.css";
import "./interface-standard.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: testEnvironment ? "DoorGo Test" : "DoorGo",
  description: "Door Shop Operations",
  applicationName: testEnvironment ? "DoorGo Test" : "DoorGo",
  icons: {
    icon: [
      { url: "/brand/v2/doorgo-app-32.png", type: "image/png", sizes: "32x32" },
      { url: "/brand/v2/doorgo-app-16.png", type: "image/png", sizes: "16x16" },
    ],
    apple: [{ url: "/brand/v2/doorgo-app-180.png", sizes: "180x180", type: "image/png" }],
  },
  appleWebApp: { capable: true, title: testEnvironment ? "DoorGo Test" : "DoorGo", statusBarStyle: "default" },
};

export const viewport: Viewport = { themeColor: "#F3EFE8" };

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      className={`${geistSans.variable} ${geistMono.variable} h-full antialiased`}
    >
      <body className="min-h-full flex flex-col">{testEnvironment && <div className="doorgo-test-banner" role="status">TEST ENVIRONMENT · v1.1.3 · Synthetic data only · External sending disabled</div>}{children}</body>
    </html>
  );
}
