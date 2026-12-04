'use client';

import Link from 'next/link';
import { Smartphone } from 'lucide-react';
import { AppShell } from '@/components/radio/app-shell';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';

export default function CheckoutCallbackPage() {
  return (
    <AppShell>
      <div className="mx-auto max-w-md py-8">
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <Smartphone className="size-5 text-[var(--color-accent)]" />
              Upgrade on Android
            </CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <p className="text-sm text-muted-foreground">
              PekSoft Plus subscriptions are handled directly through Google
              Play inside the PekSoft Radio Android app. Web checkout is no
              longer used.
            </p>
            <div className="flex gap-2">
              <Link href="/checkout" className="flex-1">
                <Button variant="signal" className="w-full">
                  Get the Android App
                </Button>
              </Link>
              <Link href="/home" className="flex-1">
                <Button variant="outline" className="w-full">
                  Start Listening
                </Button>
              </Link>
            </div>
          </CardContent>
        </Card>
      </div>
    </AppShell>
  );
}
