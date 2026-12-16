import {useState} from 'react';
import {useAdminEditor} from '../../components/manager/AdminEditing';
export function PermissionContrastHarness(){
 const [level,setLevel]=useState('none');const editor=useAdminEditor();
 return <form {...editor.formProps} onSubmit={event=>{event.preventDefault();editor.complete(true);}}><div className="admin-access-levels">{['none','view','use'].map(value=><label key={value} data-selected={level===value}><input type="radio" name="permission-test" value={value} checked={level===value} onChange={()=>setLevel(value)}/>{value}</label>)}</div><button data-admin-save type="submit">Save</button></form>;
}
