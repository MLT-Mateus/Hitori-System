import type { ReactNode } from 'react';
import './style.css';
export const metadata = { title: 'Hitori — Portfolio Studio', description:'Seu trabalho, sua história. Crie seu portfólio profissional.', icons: { icon: '/brand/hitori.svg' } };
export default function Layout({ children }: {children: ReactNode}) {
  return <html lang="pt-BR"><body>{children}</body></html>;
}

