import type {ButtonHTMLAttributes,ReactNode} from 'react';
import {Icon,type IconName} from './Icon';
export function Button({icon,variant='secondary',className='',children,...props}:ButtonHTMLAttributes<HTMLButtonElement>&{icon?:IconName;variant?:'primary'|'secondary'|'quiet'|'danger'}){return <button type="button" {...props} className={`dg-button dg-button-${variant} ${className}`}>{icon?<Icon name={icon}/>:null}{children}</button>;}
export function ActionGroup({label,icon,children,open=false}:{label:string;icon:IconName;children:ReactNode;open?:boolean}){return <details className="dg-action-group" open={open}><summary><Icon name={icon}/><span>{label}</span><Icon name="chevron"/></summary><div className="dg-action-items">{children}</div></details>;}
export function Field({label,children,hint}:{label:string;children:ReactNode;hint?:string}){return <label className="dg-field"><span>{label}</span>{children}{hint?<small>{hint}</small>:null}</label>;}
