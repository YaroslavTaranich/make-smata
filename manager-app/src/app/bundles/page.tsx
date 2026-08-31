import Link from "next/link";
import { ArrowRight, PackageOpen, Plus } from "lucide-react";
import { createBundle } from "@/app/actions";
import { ActionForm, SubmitButton } from "@/components/action-form";
import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { directus } from "@/lib/directus";

type Bundle = {
  id: string;
  code: string;
  name: string;
  event_type: string | null;
  active: boolean;
  version: number;
};

export default async function BundlesPage() {
  const { data } = await directus<Bundle[]>("/items/bundle_templates?limit=-1&sort=name");
  return (
    <div className="mx-auto max-w-7xl space-y-6">
      <header>
        <h1 className="text-3xl font-semibold tracking-tight">Комплекты</h1>
        <p className="mt-2 text-slate-500">
          Откройте комплект, чтобы добавить товары и настроить количество.
        </p>
      </header>
      <div className="grid gap-4 lg:grid-cols-3">
        {data.map((bundle) => (
          <Link key={bundle.id} href={`/bundles/${bundle.id}`} className="group">
            <Card className="h-full transition group-hover:-translate-y-0.5 group-hover:shadow-md">
              <CardHeader>
                <div className="flex justify-between gap-3">
                  <div className="grid size-10 place-items-center rounded-xl bg-slate-100">
                    <PackageOpen className="size-5" />
                  </div>
                  <Badge>{bundle.active ? "Активен" : "Выключен"}</Badge>
                </div>
              </CardHeader>
              <CardContent>
                <CardTitle>{bundle.name}</CardTitle>
                <p className="mt-2 text-sm text-slate-500">
                  {bundle.event_type || "Для разных типов мероприятий"}
                </p>
                <div className="mt-5 flex items-center justify-between text-xs text-slate-400">
                  <span>Версия {bundle.version}</span>
                  <span className="flex items-center gap-1 font-semibold text-slate-700">
                    Редактировать состав <ArrowRight className="size-3" />
                  </span>
                </div>
              </CardContent>
            </Card>
          </Link>
        ))}
      </div>
      <Card className="max-w-3xl">
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Plus className="size-5" />
            Новый комплект
          </CardTitle>
        </CardHeader>
        <CardContent>
          <ActionForm action={createBundle} className="grid gap-3 sm:grid-cols-[1fr_1fr_auto]">
            <Input name="name" required placeholder="Например, Конференция до 100 гостей" />
            <Input name="event_type" placeholder="Тип мероприятия" />
            <SubmitButton>Создать</SubmitButton>
          </ActionForm>
          <p className="mt-3 text-xs text-slate-500">
            После создания откройте карточку и добавьте оборудование из каталога.
          </p>
        </CardContent>
      </Card>
    </div>
  );
}
