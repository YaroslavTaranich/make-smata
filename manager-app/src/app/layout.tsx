import type { Metadata } from "next";
import { Sidebar } from "@/components/sidebar";
import "./globals.css";

export const metadata: Metadata = {
  title: "Make Smeta — менеджер",
  description: "Каталог, партнёры, комплекты и сметы",
};

export const dynamic = "force-dynamic";

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="ru">
      <body>
        <div className="min-h-screen md:flex">
          <Sidebar />
          <main className="min-w-0 flex-1 px-4 pb-28 pt-5 sm:px-6 md:pb-8 md:pt-6 lg:p-8">
            {children}
          </main>
        </div>
      </body>
    </html>
  );
}
