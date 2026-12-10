import type { MetadataRoute } from 'next';
import { serverEnvironment } from '../lib/environment/server';
export default function manifest(): MetadataRoute.Manifest {
 const test = serverEnvironment() === 'test';
 return { ...{"id": "/", "name": "DoorGo", "short_name": "DoorGo", "description": "Door Shop Operations", "start_url": "/", "scope": "/", "display": "standalone", "background_color": "#F3EFE8", "theme_color": "#F3EFE8", "icons": [{"src": "/brand/v2/doorgo-app-192.png", "sizes": "192x192", "type": "image/png", "purpose": "any"}, {"src": "/brand/v2/doorgo-app-512.png", "sizes": "512x512", "type": "image/png", "purpose": "any"}, {"src": "/brand/v2/doorgo-maskable-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable"}]}, id: test ? '/doorgo-test' : '/', name: test ? 'DoorGo Test' : 'DoorGo', short_name: test ? 'DoorGo Test' : 'DoorGo', theme_color: test ? '#F6C453' : '#F3EFE8' } as MetadataRoute.Manifest;
}
