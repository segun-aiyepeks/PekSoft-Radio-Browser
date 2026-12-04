import type { Metadata } from 'next';
import { Roboto } from 'next/font/google';
import { APP_NAME } from '@peksoft/shared';
import { AppProviders } from '@/components/providers';
import { buildWebsiteJsonLd, getSiteUrl } from '@/lib/seo';
import './globals.css';

const roboto = Roboto({
  subsets: ['latin'],
  weight: ['400', '500', '700'],
  variable: '--font-roboto',
  display: 'swap',
});

export const metadata: Metadata = {
  metadataBase: new URL(getSiteUrl()),
  title: {
    default: APP_NAME,
    template: `%s | ${APP_NAME}`,
  },
  description: 'Every radio station in the world, one tap away.',
  alternates: {
    canonical: '/',
  },
  openGraph: {
    type: 'website',
    siteName: APP_NAME,
    title: APP_NAME,
    description: 'Every radio station in the world, one tap away.',
    images: [{ url: '/opengraph-image', width: 1200, height: 630, alt: APP_NAME }],
  },
  twitter: {
    card: 'summary_large_image',
    title: APP_NAME,
    description: 'Every radio station in the world, one tap away.',
    images: ['/opengraph-image'],
  },
  other: {
    'google-adsense-account':
      process.env.NEXT_PUBLIC_ADSENSE_CLIENT_ID?.trim() ||
      'ca-pub-1076702917123958',
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  const websiteJsonLd = buildWebsiteJsonLd();
  const adsenseClient =
    process.env.NEXT_PUBLIC_ADSENSE_CLIENT_ID?.trim() ||
    'ca-pub-1076702917123958';
  return (
    <html
      lang="en"
      data-theme="dark"
      className={`dark ${roboto.variable}`}
    >
      <head>
        <script
          async
          src={`https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=${adsenseClient}`}
          crossOrigin="anonymous"
        />
      </head>
      <body
        style={{ fontFamily: 'var(--font-roboto), Roboto, system-ui, sans-serif' }}
        className="min-h-screen bg-background text-foreground font-sans antialiased"
      >
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{ __html: JSON.stringify(websiteJsonLd) }}
        />
        <AppProviders>{children}</AppProviders>
      </body>
    </html>
  );
}
