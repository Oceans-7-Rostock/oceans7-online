import React, { useEffect, useState } from 'react'
import { supabase } from './supabaseClient'
import Login from './components/Login.jsx'
import Dashboard from './components/Dashboard.jsx'
export default function App(){ const [session,setSession]=useState(null); useEffect(()=>{ supabase.auth.getSession().then(({data:{session}})=>setSession(session)); const {data:sub}=supabase.auth.onAuthStateChange((_e,s)=>setSession(s)); return ()=>sub.subscription.unsubscribe() },[]); if(!session) return <Login/>; return <Dashboard session={session}/> }
