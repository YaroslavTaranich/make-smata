import Link from "next/link";
import { ArrowRight, Boxes, CircleAlert, FileText, Handshake, PackageOpen } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { collectionCount } from "@/lib/directus";

export default async function DashboardPage() {
  const [catalog, sources, partners, bundles, estimates, review] = await Promise.all([
    collectionCount("catalog_items", "filter[active][_eq]=true"),
    collectionCount("stock_sources"),
    collectionCount("partners", "filter[active][_eq]=true"),
    collectionCount("bundle_templates", "filter[active][_eq]=true"),
    collectionCount("estimates"),
    collectionCount(
      "catalog_items",
      "filter[active][_eq]=true&filter[normalization_status][_eq]=needs_review",
    ),
  ]);
  const stats = [
    ["Каталог", catalog, "активных позиций", Boxes, "/catalog"],
    ["Источники", sources, "свои и партнёрские", Handshake, "/catalog"],
    ["Партнёры", partners, "активных", Handshake, "/partners"],
    ["Комплекты", bundles, "доступно менеджеру", PackageOpen, "/bundles"],
    ["Сметы", estimates, "всего", FileText, "/estimates"],
  ] as const;
  return (
    <div className="mx-auto max-w-7xl space-y-7">
      <header className="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
        <div>
          <Badge className="mb-3 bg-emerald-100 text-emerald-800">Система подключена</Badge>
          <h1 className="text-3xl font-semibold tracking-tight">Добрый день</h1>
          <p className="mt-2 text-slate-500">Каталог, комплекты и сметы в одном рабочем месте.</p>
        </div>
        <Link
          href="/estimates"
          className="inline-flex h-11 items-center justify-center gap-2 rounded-xl bg-slate-950 px-4 text-sm font-semibold text-white"
        >
          Новая смета <ArrowRight className="size-4" />
        </Link>
      </header>
      <section className="grid gap-4 md:grid-cols-2 xl:grid-cols-5">
        {stats.map(([label, value, note, Icon, href]) => (
          <Link key={label} href={href}>
            <Card className="h-full transition hover:-translate-y-0.5 hover:shadow-md">
              <CardContent className="pt-5">
                <Icon className="mb-5 size-5 text-slate-400" />
                <div className="text-3xl font-semibold">{value}</div>
                <div className="mt-1 text-sm font-medium">{label}</div>
                <div className="text-xs text-slate-500">{note}</div>
              </CardContent>
            </Card>
          </Link>
        ))}
      </section>
      <Card className="border-amber-200 bg-amber-50">
        <CardHeader>
          <CardTitle className="flex items-center gap-2 text-amber-950">
            <CircleAlert className="size-5" />
            Требуют внимания
          </CardTitle>
        </CardHeader>
        <CardContent className="flex flex-col items-start gap-3 sm:flex-row sm:items-center sm:justify-between">
          <p className="text-sm text-amber-900">
            <strong>{review}</strong> карточек ещё отмечены как требующие проверки названия или
            категории.
          </p>
          <Link
            href="/catalog?review=1"
            className="text-sm font-semibold text-amber-950 underline underline-offset-4"
          >
            Открыть список
          </Link>
        </CardContent>
      </Card>
    </div>
  );
}
