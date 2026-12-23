import type { Metadata, Viewport } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import "./globals.css";
import "./interface-standard.css";

const dedicated = process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT === 'dedicated-business';
const appName = dedicated ? 'DoorGo' : 'DoorGo Blank Pilot';

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: appName,
  description: "Door Shop Operations",
  applicationName: appName,
  icons: {
    icon: [
      { url: "/brand/v2/doorgo-app-32.png", type: "image/png", sizes: "32x32" },
      { url: "/brand/v2/doorgo-app-16.png", type: "image/png", sizes: "16x16" },
    ],
    apple: [{ url: "/brand/v2/doorgo-app-180.png", sizes: "180x180", type: "image/png" }],
  },
  appleWebApp: { capable: true, title: appName, statusBarStyle: "default" },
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
      <body className="min-h-full flex flex-col">{!dedicated && <div role="status" style={{padding:"4px 12px",background:"#e5edf5",color:"#243b53",fontSize:12}}>DoorGo Blank Pilot — internal test only</div>}{children}</body>
    </html>
  );
}
