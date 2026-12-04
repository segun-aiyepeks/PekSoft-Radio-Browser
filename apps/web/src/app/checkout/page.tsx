'use client';

import { Suspense, useState } from 'react';
import Link from 'next/link';
import { useSearchParams } from 'next/navigation';
import { Download, ExternalLink, ShieldCheck, Smartphone } from 'lucide-react';
import type { BillingPlanPeriod } from '@peksoft/shared';
import { AppShell } from '@/components/radio/app-shell';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card';
import {
  ANDROID_APK_DOWNLOAD_URL,
  GOOGLE_PLAY_URL,
} from '@/lib/mobile-links';

function CheckoutContent() {
  const searchParams = useSearchParams();
  const initialPeriod: BillingPlanPeriod =
    searchParams.get('period') === 'monthly' ? 'monthly' : 'annual';

  const [period, setPeriod] = useState<BillingPlanPeriod>(initialPeriod);
  const amount = period === 'annual' ? '₦12,000 / year' : '₦1,500 / month';

  return (
    <div className="mx-auto max-w-lg space-y-6 py-4">
      <div>
        <Badge variant="outline" className="mb-2">
          ANDROID · GOOGLE PLAY
        </Badge>
        <h1 className="font-heading text-3xl font-bold tracking-tight">
          Get PekSoft Plus on Android
        </h1>
        <p className="text-sm text-muted-foreground">
          Subscriptions are billed securely through Google Play inside the
          PekSoft Radio Android app.
        </p>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Upgrade on the Android App</CardTitle>
          <CardDescription>
            Choose a plan to preview, then complete your subscription on
            Android via Google Play.
          </CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="grid grid-cols-2 gap-3">
            <Button
              type="button"
              variant={period === 'monthly' ? 'signal' : 'outline'}
              onClick={() => setPeriod('monthly')}
            >
              Monthly · ₦1,500
            </Button>
            <Button
              type="button"
              variant={period === 'annual' ? 'signal' : 'outline'}
              onClick={() => setPeriod('annual')}
            >
              Annual · ₦12,000
            </Button>
          </div>

          <div className="rounded-xl border border-border bg-muted/40 p-4 text-sm">
            <div className="flex items-center justify-between font-medium">
              <span>PekSoft Plus ({period})</span>
              <span>{amount}</span>
            </div>
            <p className="mt-2 text-xs text-muted-foreground">
              PekSoft Plus is currently available exclusively on Android via
              Google Play. iPhone (iOS) and web billing are planned for a future
              update — you can still stream all 40,000+ stations free on the
              web.
            </p>
          </div>

          <div className="space-y-2.5">
            <a
              href={GOOGLE_PLAY_URL}
              target="_blank"
              rel="noopener noreferrer"
              className="block"
            >
              <Button variant="signal" size="lg" className="w-full">
                <Smartphone className="size-4" />
                Open on Google Play
                <ExternalLink className="size-4" />
              </Button>
            </a>

            <a
              href={ANDROID_APK_DOWNLOAD_URL}
              target="_blank"
              rel="noopener noreferrer"
              className="block"
            >
              <Button variant="outline" size="lg" className="w-full">
                <Download className="size-4" />
                Download Latest Android APK
              </Button>
            </a>
          </div>

          <ol className="space-y-1.5 rounded-xl border border-border bg-background p-4 text-xs text-muted-foreground">
            <li>1. Install PekSoft Radio Browser on your Android phone.</li>
            <li>2. Sign in with your Google account.</li>
            <li>
              3. Open <strong className="text-foreground">Plus</strong> in the
              app to subscribe with Google Play.
            </li>
          </ol>

          <div className="flex items-center justify-between pt-1 text-xs text-muted-foreground">
            <span className="flex items-center gap-1.5">
              <ShieldCheck className="size-3.5 text-[var(--color-success)]" />
              Billed securely by Google Play
            </span>
            <Link
              href="/home"
              className="font-medium text-foreground underline underline-offset-4"
            >
              Listen Free on Web
            </Link>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}

export default function CheckoutPage() {
  return (
    <AppShell>
      <Suspense
        fallback={
          <div className="py-12 text-center text-sm text-muted-foreground">
            Loading checkout…
          </div>
        }
      >
        <CheckoutContent />
      </Suspense>
    </AppShell>
  );
}
