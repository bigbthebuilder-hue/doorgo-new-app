import type {AnchorHTMLAttributes,ReactNode} from 'react';
export type LinkProps={href:string;prefetch?:boolean};
export default function Link({href,children,prefetch:_,...props}:AnchorHTMLAttributes<HTMLAnchorElement>&LinkProps&{children?:ReactNode}){void _;return <a {...props} href={href}>{children}</a>;}
export function useLinkStatus(){return{pending:false};}
