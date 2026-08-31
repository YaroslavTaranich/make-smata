import { Plus } from "lucide-react";
import { createPartner } from "@/app/actions";
import { ActionForm, SubmitButton } from "@/components/action-form";
import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { directus } from "@/lib/directus";

type Partner = {
  id: string;
  partner_id: string;
  name: string;
  active: boolean;
  selection_rank: number;
  contact_person: string | null;
  phone: string | null;
  email: string | null;
};
type Source = { partner_id: string | null };

export default async function PartnersPage() {
  const [{ data: partners }, { data: sources }] = await Promise.all([
    directus<Partner[]>("/items/partners?limit=-1&sort=selection_rank"),
    directus<Source[]>("/items/stock_sources?limit=-1&fields=partner_id"),
  ]);
  const counts = new Map<string, number>();
  sources.forEach(
    (source) =>
      source.partner_id && counts.set(source.partner_id, (counts.get(source.partner_id) ?? 0) + 1),
  );
  return (
    <div className="mx-auto max-w-7xl space-y-6">
      <header>
        <h1 className="text-3xl font-semibold tracking-tight">Партнёры</h1>
        <p className="mt-2 text-slate-500">
          Контакты, приоритет и оборудование, которое можно взять в добор.
        </p>
      </header>
      <div className="grid gap-4 lg:grid-cols-3">
        {partners.map((partner) => (
          <Card key={partner.id}>
            <CardHeader>
              <div className="flex items-start justify-between">
                <div>
                  <CardTitle>{partner.name}</CardTitle>
                  <div className="mt-1 text-xs text-slate-500">{partner.partner_id}</div>
                </div>
                <Badge
                  className={partner.active ? "bg-emerald-100 text-emerald-800" : "bg-slate-100"}
                >
                  {partner.active ? "Активен" : "Выключен"}
                </Badge>
              </div>
            </CardHeader>
            <CardContent>
              <div className="grid grid-cols-2 gap-3 text-sm">
                <div className="rounded-xl bg-slate-50 p-3">
                  <div className="text-xs text-slate-500">Приоритет</div>
                  <div className="mt-1 text-xl font-semibold">{partner.selection_rank}</div>
                </div>
                <div className="rounded-xl bg-slate-50 p-3">
                  <div className="text-xs text-slate-500">Позиций</div>
                  <div className="mt-1 text-xl font-semibold">{counts.get(partner.id) ?? 0}</div>
                </div>
              </div>
              <div className="mt-4 text-sm text-slate-600">
                {partner.contact_person || partner.phone || partner.email
                  ? [partner.contact_person, partner.phone, partner.email]
                      .filter(Boolean)
                      .join(" · ")
                  : "Контакты пока не заполнены"}
              </div>
            </CardContent>
          </Card>
        ))}
      </div>
      <Card className="max-w-2xl">
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Plus className="size-5" />
            Добавить партнёра
          </CardTitle>
        </CardHeader>
        <CardContent>
          <ActionForm action={createPartner} className="grid gap-3 sm:grid-cols-[1fr_140px_auto]">
            <Input name="name" required placeholder="Название партнёра" />
            <Input name="selection_rank" type="number" min="20" defaultValue="200" required />
            <SubmitButton>Добавить</SubmitButton>
          </ActionForm>
          <p className="mt-3 text-xs text-slate-500">
            После создания оборудование партнёра добавляется в разделе каталога.
          </p>
        </CardContent>
      </Card>
    </div>
  );
}
