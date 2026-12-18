((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Aj,Ak,Al,A0,Am,A4,G,An,Ao,X,U,Ap,Aq,Ar,A={
nPs(d){var x,w,v,u,t=null,s=V.wf(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=new D.e(s).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(s).aY(r)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aY(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=L.dS
break A}u=L.eS
break A}s=A.nfe(v,w?t:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),t,x,u,s)
x=d.a.c.b.b
v=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aY(p)
return B.a([s,A.nfe(t,t,new D.e(d.a.c.b.b).q0(o),v,t,x)],y.Z)},
oy0(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pk(x.gpB(),t)
x=A.nfe(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x)
break A}return x},
nOv(d,e,f){var x,w=null,v=d.c
v.toString
v=E.dN(v)
x=d.c
x.toString
x=B.a([B.J(w,w,w,B.d(e,w,w,w,w,w,w,w,w,w,v.b.e.u(E.dN(x).a.e),w,w,w,w,w),!1,w,w,w,w,w,!1,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),T.ar],y.p)
C.d.D(x,f)
return new E.LC(B.h(x,C.k,w,C.b,C.j,0,C.c),M.b3,w)},
oy8(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=V.wd(d.a.c),t=d.a.c,s=t.b.b
return A.nOv(d,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),B.a([new E.bMA(u.c,u.a,u.b,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new A.kgS(d),V.we(t),null)],y.p))},
nOQ(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e="Estimate and actual time",d="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",a0="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",a1="Gesch\xe4tzte und tats\xe4chliche Zeit",a2=a3.c
a2.toString
a2=E.dN(a2)
x=a3.c
x.toString
w=a2.b.r.u(E.dN(x).a.f)
x=new D.e(a3.a.c.b.b).j(e,d,a0,a1)
a2=y.p
v=B.a([],a2)
u=a3.a.c.glk().length
t=a3.a
if(u===0)v.push(B.d(new D.e(t.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),f,f,f,f,f,f,f,f,f,w,f,f,f,f,f))
else{u=t.c
t=u.b.b
s=B.d(new D.e(t).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit."),f,f,f,f,f,f,f,f,f,w,f,f,f,f,f)
t=new D.e(t).j(e,d,a0,a1)
u=V.wc(u)
r=B.a([],y.c)
for(q=V.wb(a3.a.c),p=q.length,o=y.B,n=0;n<q.length;q.length===p||(0,B.H)(q),++n){m=q[n]
l=B.a([],o)
for(k=m.b,j=k.length,i=0;i<k.length;k.length===j||(0,B.H)(k),++i){h=k[i]
g=h.b
if(g!=null)l.push(new P.cG(h.a/60,g/60))}r.push(new P.dd(m.a,l))}C.d.D(v,B.a([s,T.ar,E.nGA(new A.kgI(a3),new A.kgJ(a3),a4,t,u,r)],a2))}return A.nOv(a3,x,v)},
oBj(d){var x=null
return AG.vH(G.er(!1,B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.lmJ(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),!0,!1,C.H,!0,!0),new A.lmK(d),y.H)},
oAJ(d){return new A.lfG(d)},
nQQ(d){var x
d.e.fJ(M.dr)
x=d.a.c
new A.lh8().$1(x.c)
x.W()},
oB4(a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Aufgaben",g=a0.a.c,f=g.c,e=g.gjo(),d=J.hf(a0.a.c.z.a[3])&&f.gng()
g=a0.a.c
x=y.p
w=B.a([a0.r7(F.eof,new D.e(g.b.b).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren"),g.gdV(),!0),a0.giB()],x)
g=a0.a.c.b.b
g=E.nGB(a0.e,new D.e(g).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.liT(a0),new D.e(g).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"))
v=A.oAt(a0)
u=f.giZ()
t=a0.a
if(u===0)u=new D.e(t.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{u=t.c.b.b
u=new D.e(u).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(u).dL(f.giZ())+")"}v=E.kn(B.d(u,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),F.eoo,!1,i,v,!1)
u=a0.a.c
t=u.e
s=t?K.ZF:K.MD
u=u.b.b
g=B.a([g,Aa.tr(v,i,i,6,E.kn(B.d(t?new D.e(u).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(u).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new E.j4(s,i,i,i,i),!1,i,new A.liV(a0),!1),8)],x)
if(f.giZ()>0){v=B.a([],x)
u=f.a
if(u!==N.fn)v.push(E.nGo(new D.e(a0.a.c.b.b).tq(u),new A.liW(a0),!0))
for(u=f.d,u=u.gaN(u);u.B();){t=u.gF()
v.push(new E.a6m(a0.a.c.c7(t),!0,new A.liX(a0,t),i))}for(u=f.e,u=u.gaN(u);u.B();){t=u.gF()
v.push(new E.a6m(a0.a.c.cZ(t),!0,new A.liY(a0,t),i))}g.push(Ag.hX(v,M.av,C.w,8,8))}v=a0.a.c
if(v.e){u=y.N
v=E.nf5(new D.e(v.b.b).or(X.fI(v.d,u).a.a),i,K.aY3)
t=a0.a.c
s=t.b.b
r=new D.e(s).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
t=B.a([a0.r7(F.adV,new D.e(s).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),t.goq(),!0)],x)
for(s=A.nQx(a0,X.fI(a0.a.c.d,u)),q=y.j,p=0;p<3;++p){o=s[p]
n=o.b
m=a0.a.c
l=B.mz(u)
l.D(0,m.d)
m=new X.lD(l,q).gag(0)===0?i:o.c
t.push(new E.aB2(n,new E.b9F(new E.j4(o.a,i,i,i,i),n,m,i,!1,!0,i),i))}g.push(I.bd(M.L,B.a([v,E.nGH(t,r)],x),M.ax,C.w,M.L,6,8,i))}v=d?K.ZH:K.MD
u=a0.a
if(d){t=u.c
s=new D.e(t.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
k=s
s=t
t=k}else{t=u.c
s=new D.e(t.b.b).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
k=s
s=t
t=k}t=B.d(t,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
s=s.b
if(d){u.toString
u=new D.e(s.b).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck.")}else{u.toString
u=new D.e(s.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an.")}u=B.d(u,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
x=B.a([],x)
if(d){s=A.oAJ(a0)
x.push(E.kn(B.d(new D.e(a0.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,s,!1))}j=E.aAZ(x,new E.j4(v,i,i,i,i),u,t,i)
x=new A.lke()
v=a0.a.c
if(v.y!==N.eq)return a0.r9(new D.e(v.b.b).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",h),E.nfd(a0.Aq(new A.liZ(x,g,a0,j),640),v.gdV()),w)
return a0.r9(new D.e(v.b.b).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",h),E.nfd(new G.a5(new A.lj_(a0,x,g,e,j),i),v.gdV()),w)},
ozR(d,e){var x,w,v,u,t,s=null,r=e.a,q=y.N,p=B.cu([r],q),o=d.a.c
if(o.e)x=X.fI(o.d,q).a.k(0,r)
else{q=o.as
x=(q==null?s:q.b.a)===r}w=d.a.c.cZ(e.e)
r=d.a.c.e?new B.fK(!0,B.d_(E.b9A(!1,s,new A.lap(),s,!1,x),!0,s),s):new E.OU(A.m7P(w),40,s,s)
q=D.aW(e.b,d.a.c.b.b)
o=d.c
o.toString
o=B.S(o,C.z)
o=o==null?s:o.gR()
q=B.d(q,s,s,(o==null?C.x:o).a_(15)/15>=1.2?4:s,s,s,s,s,s,s,s,s,s,s,s,s)
v=d.a.c.c7(e.d)
u=d.a.c.b.b
o=u===H.ao?"\u060c ":" \xb7 "
t=E.zL(new B.a6(!0,new A.Fr(24,r,s),s),new A.laq(d,e),x,B.d(v+o+new D.e(u).hK(e.f),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),q,s)
r=d.a.c
if(r.e)t=new B.cV(B.J(s,s,x,t,!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s),s)
r=r.b.b
q=e.y?new D.e(r).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(r).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
r=B.a([I.R(E.nGD(t,B.a([new Ah.ej(q,s,new A.lar(d,p,e),!1,s),new Ah.ej(new D.e(r).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),s,new A.las(d,p),!0,s)],y.C)),1)],y.p)
if(!d.a.c.e)r.push(new B.n(Al.z_,A.oAY(d,e),s))
return I.D(r,C.h,s,C.b,C.j,0,s,s)},
nQx(d,e){var x,w,v,u=e.gf8(e)&&J.n8(d.a.c.z.a[3],new A.lb6(e)).cK(0,new A.lb7()),t=d.a
if(u){x=t.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=t.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}t.toString
w=w.b.b
return B.a([new B.Ms(K.MD,x,new A.lb8(d,e,u)),new B.Ms(F.eo7,new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.lb9(d,e)),new B.Ms(F.eoc,new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.lba(d,e))],y.K)},
oAY(d,e){var x,w,v,u,t,s,r,q=null,p="Task actions",o="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",n="Aufgabenaktionen",m=d.a.c.b.b,l=new D.e(m).j(p,o,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",n),k=m===H.ao?"\u060c ":" \xb7 ",j=e.a
m=new D.e(m).j(p,o,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",n)
x=y.x
w=B.a([],x)
for(v=A.nQx(d,B.cu([j],y.N)),u=0;u<3;++u){t=v[u]
s=B.a([],x)
r=t.b
if(r===new D.e(d.a.c.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"))s.push(new E.Tm("",q,q,!1,!0))
s.push(new E.Tm(r,t.c,q,r===new D.e(d.a.c.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),!1))
C.d.D(w,s)}return new E.bMH(w,new A.lhj(l+k+j),m,q)},
bq_(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bq_=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cI(),$async$bq_)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bq_,w)},
nQE(d,e){return A.bq_(d,e,new A.lgU(d,e))},
ejB(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ejB=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbS(null,new A.lgz(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ejB)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bq_(d,e,new A.lgA(d,e,u)),$async$ejB)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejB,w)},
lbf(d){return A.oAc(d)},
oAc(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lbf=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u={}
t=d.a.c
s=t.c
u.a=s.a
u.b=s.b
u.c=s.d
u.d=s.e
v=d.c
v.toString
t=t.b.b
x=2
return B.ae(A.mbS(new A.ldZ(u,d),new A.le_(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lbf)
case 2:return B.ap(null,w)}})
return B.aq($async$lbf,w)},
oAt(d){return new A.lfn(d)},
oHh(d){return new G.a5(new A.m4G(d),null)},
mbS(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mcP(x,i))
return E.o5L(e,g,v==null?C.aD:v,w,i)}return E.n40(new A.mcQ(d,h,e,f,i),g,i)},
oCd(d){var x=new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),w=B.a([d.giB()],y.p)
return d.r9(x,d.Ap(new A.lyq(d)),w)},
nRg(d){var x=null,w=d.a.c,v=new D.e(w.b.b).qj(w.Q)
w=d.a.c.b.b
return I.D(B.a([d.GG(K.HE,new D.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche"),new A.ls3(d)),A8.e4,I.R(B.J(x,x,x,new B.a6(!0,new G.a5(new A.ls4(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),1),A8.e4,d.GG(K.xy,new D.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"),new A.ls5(d))],y.p),C.h,x,C.b,C.j,0,x,x)},
nRd(d){var x,w,v,u,t,s,r,q,p=null,o=d.a.c,n=o.Q,m=o.jc(n)
o=d.a.c
x=o.b.e
w=AH.vd(o)
o=d.c
o.toString
v=E.dN(o).b
o=d.c
o.toString
u=E.dN(o).a
o=d.a.c.b.b
t=new D.e(o).gn7()
s=E.nGr(p,p,p,w.b,p,new D.e(o).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme"),new D.e(o).pu(m,x),160,w.a,t)
t=v.r
o=u.f
r=y.p
q=B.h(B.a([B.d(new D.e(d.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),p,p,p,p,p,p,p,p,p,t.u(o),p,p,p,p,p),An.iG,B.d(new D.e(d.a.c.b.b).aY(x),p,p,p,p,p,p,p,p,p,v.b.u(u.e),p,p,p,p,p),A7.br,B.d(new D.e(d.a.c.b.b).oZ(m,x),p,p,p,p,p,p,p,p,p,t.u(o),p,p,p,p,p)],r),C.v,p,C.b,C.j,0,C.c)
o=B.a([],r)
t=d.c
t.toString
t=B.S(t,C.z)
t=t==null?p:t.gR()
if((t==null?C.x:t).a_(15)/15>=1.2)C.d.D(o,B.a([B.Q(s,p,p),T.ar,q],r))
else o.push(I.D(B.a([s,A3.eo,I.R(q,1)],r),C.h,p,C.b,C.j,0,p,p))
if(d.a.c.mp(n).length!==0)C.d.D(o,B.a([U.jd,K.aXL,U.jd,A.oCr(d,n)],r))
o.push(R.l)
t=A.ltx(d)
o.push(E.C9(!1,B.d(new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),K.xz,!1,p,t))
return new E.LC(B.h(o,C.k,p,C.b,C.j,0,C.c),M.b3,p)},
nRa(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=a6.a.c,a4=a3.Q,a5=a3.mp(a4)
if(a5.length===0)return E.aAZ(C.aD,F.aY_,a2,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),a2)
x=new A.lrV(a6,a4)
a3=a6.a.c.pv(a4,a7)
w=y.p
v=B.a([],w)
for(u=a6.a.c.nl(a4),t=u.length,s=y.w,r=y.V,q=0;q<u.length;u.length===t||(0,B.H)(u),++q){p=u[q]
o=a6.c
o.toString
o=B.a2(o,C.z,s)
o=o==null?a2:o.w
o=o==null?a2:o.gR()
o=(o==null?C.x:o).a_(15)
n=a6.a
o=o/15>=1.2?new D.e(n.c.b.b).nk(p)+"\n"+B.aC(x.$1(p)):new D.e(n.c.b.b).nk(p)
n=a6.c
n.toString
n=B.a2(n,C.z,s)
n=n==null?a2:n.w
n=n==null?a2:n.gR()
if((n==null?C.x:n).a_(15)/15>=1.2)n=a2
else{n=x.$1(p)
m=a6.c.q(r)
m=m==null?a2:m.w
if(m==null)m=$.eyf()
l=a6.c.q(r)
l=l==null?a2:l.w
if(l==null)l=$.eyf()
l=new B.N(n,a2,m.b.e.u(l.a.f),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2)
n=l}m=B.a([],w)
for(l=C.d.gaN(a5),k=new B.mb(l,new A.lrN(p));k.B();){j=l.gF().a
i=j[4]
h=a6.a.c.b.b
g=D.aW(j[3],h)
h=new D.e(h).fN(j[5])
f=new D.e(a6.a.c.b.b).fN(j[1])
e=a6.a.c
d=e.b.b===H.ao?"\u060c ":" \xb7 "
e=e.c7(j[4])
a0=a6.c
a0.toString
a0=B.a2(a0,C.z,s)
a0=a0==null?a2:a0.w
a0=a0==null?a2:a0.gR()
a0=(a0==null?C.x:a0).a_(15)/15>=1.2?"\n"+new D.e(a6.a.c.b.b).aY(j[1]-j[5]):""
a1=a6.c
a1.toString
a1=B.a2(a1,C.z,s)
a1=a1==null?a2:a1.w
a1=a1==null?a2:a1.gR()
j=(a1==null?C.x:a1).a_(15)/15>=1.2?a2:new B.n(Ax.p8,new B.N(new D.e(a6.a.c.b.b).aY(j[1]-j[5]),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),a2)
m.push(new E.OW(new B.N(g,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),new B.N(h+"\u2013"+f+d+e+a0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),new A.Fr(24,new A.bmo(i,a2),a2),j,a2,!1,a2))}v.push(new E.aAP(new B.N(o,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),B.h(m,C.k,a2,C.b,C.j,0,C.c),n,p,a2))}return E.nGk(v,a3,AM.dF,!0,new A.lrO(a6,a4),y.k)},
oCr(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Hours logged",j="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",i="\u8a18\u9332\u3057\u305f\u6642\u9593",h="Erfasste Stunden",g=y.k,f=J.kz(7,g)
for(x=0;x<7;++x)f[x]=B.U(B.an(e),B.aw(e),B.aG(e)+x,0,0,0,0)
w=d.a.c.hp(e)
v=y.s
u=B.a([],v)
for(g=G.a_(f,0,g),t=J.P(g.a),g=g.b,s=new G.a0(t,g);s.B();){r=s.c
r=r>=0?new B.v(g+r,t.gF()):B.M(B.Y())
q=d.a.c.b.b
u.push(new D.e(q).gcs()[B.b5(r.b)-1]+" "+new D.e(q).aY(w[r.a]))}g=d.a.c.b.b
t=new D.e(g).j(k,j,i,h)
g=C.d.aD(u,new D.e(g).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=f[p]
u=d.a.c.b.b
v.push(u===H.ao?H.ce[B.b5(o)-1]:new D.e(u).gcs()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(k,j,i,h)
s=B.a([],y.B)
for(r=G.a_(w,0,y.S),q=J.P(r.a),r=r.b,n=new G.a0(q,r);n.B();){m=n.c
m=m>=0?new B.v(r+m,q.gF()):B.M(B.Y())
s.push(new P.cG(m.a,m.b/60))}u=B.a([new P.dd(u,s)],y.c)
s=new D.e(d.a.c.b.b).j(k,j,i,h)
r=d.c
r.toString
r=B.S(r,C.z)
r=r==null?l:r.gR()
return B.J(l,l,l,new B.a6(!0,E.nGm(v,new A.lyK(d),160*C.i.G((r==null?C.x:r).a_(15)/15,1,1.6),s,u),l),!1,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,t,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,g)},
lsI(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lsI=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.F)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbS(new A.lto(u,d),new A.ltp(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lsI)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n43(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lsI,w)},
ltx(d){return new A.ltF(d)},
oBP(d){return new A.ltT(d)},
lxs(d){var x=0,w=B.ar(y.H),v
var $async$lxs=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.n40(new A.lxZ(d),v,y.y),$async$lxs)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fc(H.bj)}return B.ap(null,w)}})
return B.aq($async$lxs,w)},
niG(d,e,f,g,h,i,j){var x,w,v,u=null,t=B.d(e,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),s=d.c
s.toString
s=B.S(s,C.z)
s=s==null?u:s.gR()
s=(s==null?C.x:s).a_(15)/15>=1.2?B.d(f.$1(i),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u):u
x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?u:x.gR()
if((x==null?C.x:x).a_(15)/15>=1.2)x=u
else{x=f.$1(i)
w=d.c
w.toString
w=E.dN(w)
v=d.c
v.toString
v=B.d(x,u,u,u,u,u,u,u,u,u,w.b.e.u(E.dN(v).a.f),u,u,u,u,u)
x=v}return E.zL(u,new A.lrl(i,d,e,h,f,g,j),!1,s,t,x)},
oC_(a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="Weekly target",d="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a0="Wochenziel",a1=a3.a.c.b,a2=a3.c
a2.toString
a2=E.dN(a2)
x=a3.a.c.cZ("maya")
w=new D.e(a3.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
v=A.m7P(x)
u=B.d(x,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
t=a3.a.c.b.b
u=E.zL(new A.Fr(24,new E.OU(v,40,g,g),g),g,!1,B.d(new D.e(t).j(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),u,g)
a2=a2.a.at
t=B.d(new D.e(t).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,B.dk(g,g,a2,g,g,g,g,g,g,g,g,g,g,g,g,g,g,!0,g,g,g,g,g,g,g,g),g,g,g,g,g)
v=y.p
t=B.a([u,E.zL(new A.Fr(24,new E.j4(F.aXT,g,a2,g,g),g),A.oBP(a3),!1,g,t,g)],v)
a2=a3.a.c.b.b
u=new D.e(a2).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a2=A.niG(a3,new D.e(a2).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(a2).gCU(),new A.lvU(a1),N.ix,a1.a,y.h)
s=new D.e(a3.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
r=a1.d
if(r==null)r=0
r=B.a([a2,A.niG(a3,s,new A.lvV(a3),new A.lvW(a1),AQ.xq,r,y.i),A.niG(a3,new D.e(a3.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lvX(),new A.lvY(a1),H.i9,a1.b,y.X)],v)
s=a3.a.c.b.b
a2=new D.e(s).j(e,d,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a0)
q=a1.e
q=B.a([new B.n(new B.K(8,8,8,8),E.nGz(new A.lvZ(a3),5,60,5,new A.lw_(a1),new D.e(s).j(e,d,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a0),q/60),g)],v)
s=new D.e(a3.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
p=B.a([],v)
for(o=a3.a.c.b.b,o=[new B.v(new D.e(o).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),C.fa),new B.v(new D.e(o).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),C.cT)],n=0;n<2;++n){m=o[n]
l=m.b
k=a3.c
k.toString
j=Q.et()
j=Y.ie(k,new B.cH(l,!Q.et(),!1,!1,j,C.aO),!0)
k=Q.et()?"\u2318":"Ctrl"
i=l.a
h=B.ndT(i)
i=h==null?C.acF.v(0,i):h
if(i==null)i=""
i=B.a([new E.aAR(k,g),new E.aAR(i,g)],v)
p.push(new E.OW(new B.N(m.a,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g,new B.dj(new B.fZ(g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,j,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,C.o,g,g,g,g),!1,!1,g,!0,!1,new I.b9(C.w,C.b,C.f,C.h,g,C.c,g,4,i,g),g),g,!1,g))}o=a3.a.c.b.b
m=new D.e(o).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
o=B.a([new B.n(new B.K(6,6,6,6),I.D(B.a([F.aY0,A5.aE,I.R(B.d(new D.e(o).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),1)],v),C.v,g,C.b,C.j,0,g,g),g)],v)
k=new D.e(a3.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")
v=B.a([a3.giB()],v)
return a3.r9(k,a3.Ap(new A.lw0(new A.lxh(),new A.DS(w,t,g),new A.DS(m,o,g),new A.DS(u,r,g),new A.DS(a2,q,g),new A.DS(s,p,g),a3)),v)},
oFa(d){var x=d.a.c.b.b,w=new D.e(x).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute")
x=B.a([d.r7(K.ZG,new D.e(x).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),d.gip(),!0),new G.cp(d.giB(),d.z)],y.p)
return d.r9(w,d.Ap(new A.lOw(d)),x)},
oEu(b8,b9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4=null,b5="\u060c ",b6=" \xb7 ",b7=b8.c
b7.toString
b7=B.S(b7,C.z)
b7=b7==null?b4:b7.gR()
x=b9>=560*((b7==null?C.x:b7).a_(15)/15)
w=x?Math.floor((b9-16)/2):b9
b7=b8.c
b7.toString
b7=B.S(b7,C.z)
b7=b7==null?b4:b7.gR()
if(!((b7==null?C.x:b7).a_(15)/15>=1.2)){b7=b8.c
b7.toString
b7=B.S(b7,C.z)
b7=b7==null?b4:b7.gR()
b7=w/((b7==null?C.x:b7).a_(15)/15)<330}else b7=!0
if(b7)v="\n"
else v=b8.a.c.b.b===H.ao?b5:b6
u=b8.a.c.gnR()
b7=new D.e(b8.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
t=y.p
s=B.a([],t)
if(u.length===0)s.push(E.zL(b4,b4,!1,b4,B.d(new D.e(b8.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4))
for(r=u.length,q=0;p=u.length,q<p;u.length===r||(0,B.H)(u),++q)s.push(A.oDT(b8,u[q]))
r=b8.a.c.b.b
o=B.d(new D.e(r).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4)
r=p===0?b4:new D.e(r).o1(new B.aV(u,new A.lJI(),B.aN(u).l("aV<1>")).gag(0),u.length)
r=r==null?b4:B.d(r,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4)
s.push(E.zL(F.fqf,new A.lJJ(b8),!1,r,o,b4))
n=new A.DS(b7,s,Ae.il)
m=b8.a.c.go2()
s=new D.e(b8.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
o=B.a([],t)
if(m.length===0)o.push(E.zL(b4,b4,!1,b4,B.d(new D.e(b8.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4))
for(r=G.a_(m,0,y._),p=J.P(r.a),r=r.b,l=new G.a0(p,r),k=y.w,j=y.O;l.B();){i=l.c
i=i>=0?new B.v(r+i,p.gF()):B.M(B.Y())
h=i.b
g=h.a
f=g[4]
e=b8.a.c.b.b
d=D.aW(g[3],e)
e=new D.e(e).nQ(h)
a0=b8.c
a0.toString
a0=B.a2(a0,C.z,k)
a0=a0==null?b4:a0.w
a0=a0==null?b4:a0.gR()
if((a0==null?C.x:a0).a_(15)/15>=1.2)a0="\n"
else a0=b8.a.c.b.b===H.ao?b5:b6
o.push(new E.OW(new B.N(d,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.N(e+a0+b8.a.c.c7(g[4]),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new A.Fr(24,new A.bmo(f,b4),new G.ay("today-blocks-lead-"+i.a,j)),b4,b4,!1,b4))}o.push(E.zL(F.fq9,new A.lJK(b8),!1,b4,B.d(new D.e(b8.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4))
a1=new A.DS(s,o,A_.ny)
a2=b8.a.c.gmO()
s=new D.e(b8.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
r=B.a([],t)
if(a2.length===0)r.push(E.zL(b4,b4,!1,b4,B.d(new D.e(b8.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4))
for(p=a2.length,q=0;q<a2.length;a2.length===p||(0,B.H)(a2),++q){a3=a2[q]
o=b8.a.c.b.b
l=D.aW(a3.b,o)
o=new D.e(o).gcs()[B.b5(a3.f)-1]
i=b8.c
i.toString
i=B.a2(i,C.z,k)
i=i==null?b4:i.w
i=i==null?b4:i.gR()
if((i==null?C.x:i).a_(15)/15>=1.2)i="\n"
else i=b8.a.c.b.b===H.ao?b5:b6
r.push(new E.OW(new B.N(l,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.N(o+i+b8.a.c.c7(a3.d),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new A.Fr(24,F.eon,new G.ay("today-later-lead-"+a3.a,j)),b4,new A.lJL(b8,a3),!1,b4))}a4=new A.DS(s,r,A_.nA)
s=new D.e(b8.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=B.a([],t)
for(q=0;q<5;++q){a5=H.bS[q]
p=a5.a
o=a5.b
l=A.m7P(D.aW(o,b8.a.c.b.b))
k=b8.a.c
o=D.aW(o,k.b.b)
a6=k.jk(p)
A:{if(a6!=null){k=b8.a.c.b.b
k=D.aW(a6.b,k)
break A}k=new D.e(b8.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}r.push(new E.OW(new B.N(o,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.N(k,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new A.Fr(40,new E.OU(l,40,b4,new G.ay("today-team-lead-"+p,j)),b4),b4,b4,!1,b4))}a7=new A.DS(s,r,A_.ma)
r=b8.a.c.jv(H.iS)
a8=S.ll(new A.lJM(b8,v),b8.a.c.a.e.$0(),r,y.k)
r=b8.c
r.toString
a9=E.dN(r).b
r=b8.c
r.toString
b0=E.dN(r).a
r=b8.a.c.b.b
p=$.dp()
o=new D.e(r).gcs()[B.b5(p)-1]
l=r===H.ao?b5:b6
p=B.d(o+l+new D.e(r).hK(p),b4,b4,b4,b4,b4,b4,b4,b4,b4,a9.r.u(b0.f),b4,b4,b4,b4,b4)
r=new D.e(b8.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
o=x?a9.a:a9.b
b1=B.h(B.a([p,A7.br,B.J(b4,b4,b4,B.d(r,b4,b4,b4,b4,b4,b4,b4,b4,b4,o.u(b0.e),b4,b4,b4,b4,b4),!1,b4,b4,b4,b4,b4,!1,b4,!1,b4,b4,!0,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,C.o,b4)],t),C.v,b4,C.b,C.j,0,C.c)
b2=new G.cp(A.oEg(b8,w),b8.w)
b3=new G.cp(A.oEC(b8,w),b8.y)
if(!x)return B.h(B.a([b1,R.l,b2,R.l,b3,O.b0,B.iy(new G.cp(n,b8.x),b4,b4,b4),O.b0,a1,O.b0,a7,O.b0,a8,O.b0,a4],t),C.k,b4,C.b,C.j,0,C.c)
r=new A.lJP(w)
return new B.a7(C.N,b4,b4,new B.u(w*2+16,b4,B.h(B.a([b1,O.b0,r.$2(b2,b3),A0.mv,r.$2(new A.aWh(b7,b4),new A.aWh(s,b4)),r.$3$level(B.iy(new G.cp(n.Bk(Ae.il),b8.x),b4,b4,b4),a7.Bk(A_.ma),u.length!==0),A0.mv,I.D(B.a([new B.u(w,b4,B.h(B.a([a1,A0.mv,a4],t),C.k,b4,C.b,C.j,0,C.c),b4),A3.eo,new B.u(w,b4,a8,b4)],t),C.v,b4,C.b,C.j,0,b4,b4)],t),C.k,b4,C.b,C.j,0,C.c),b4),b4)},
oEg(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jk("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lHn(k),v),v.l("b7.E"))
w=d.c
w.toString
t=E.dN(w).a
w=d.c
w.toString
s=E.dN(w).b
r=B.hQ(d.a.c.z.a[0])
w=new A.lHb(d,k,s,x,t)
if(x){v=d.a.c.c7(j.d)
q=d.c
q.toString
q=B.S(q,C.z)
q=q==null?m:q.gR()
if((q==null?C.x:q).a_(15)/15>=1.2)q="\n"
else q=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
p=v+q+new D.e(d.a.c.b.b).os(k.a)}else{if(r!=null){v=r.a
v=v[1]===H.ld&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
v=new D.e(v.b.b).l5(r,v.cZ(r.a[3]))
p=v}else{v=u.length===0?new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."):m
p=v}}v=d.a
v=x?new D.e(v.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(v.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
q=s.r
v=B.d(v,AA.m9,m,m,m,m,m,m,m,m,q.yt(x?t.Q:t.f,0.8),m,m,m,m,m)
o=d.a
if(x){o=o.c.b.b
o=D.aW(j.b,o)}else o=new D.e(o.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
n=y.p
o=B.a([v,Z.ed,B.d(o,N.jh,m,m,m,m,m,m,m,m,s.d.u(t.e),m,m,m,m,m)],n)
if(p!=null)o.push(B.d(p,m,m,m,m,m,m,m,m,m,q.u(t.f),m,m,m,m,m))
v=B.h(o,C.k,m,C.b,C.j,0,C.c)
q=d.a
if(l)l=w.$1(q.c.a.e.$0())
else{l=q.c.jv(C.eJ)
l=S.ll(new A.lHo(w),d.a.c.a.e.$0(),l,y.k)}return new G.a5(new A.lHp(x,d,u,new A.lI8(d,u,x),e,new E.LC(B.h(B.a([v,new B.n(Aw.ei,l,m)],n),C.k,m,C.cU,C.j,0,C.c),M.b3,Ay.lc)),N.iN)},
oEC(d,e){var x,w,v,u=$.dp(),t=B.U(B.an(u),B.aw(u),B.aG(u)+(1-B.b5(u)),0,0,0,0),s=d.a.c.jc(t),r=d.a.c.hp(t)
u=d.a.c
x=new D.e(u.b.b).dL(u.gj7().length)
w=new D.e(d.a.c.b.b).aY(s)
v=Math.floor((e-8)/2)
u=d.a.c.b.b
return new G.a5(new A.lKE(e,d,new A.cb3(new D.e(u).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),x,new A.lKF(d),Ai.w6),new A.cb3(new D.e(u).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),w,new A.lKG(d),Ai.w7),v,new A.epc(new D.e(u),r,null)),null)},
oDT(d,e){var x,w,v,u,t,s,r,q=null,p=d.a.c,o=p.z.a[4]
o=o==null?q:o.b
x=e.a
w=D.aW(e.b,p.b.b)
p=y.O
v=e.y
if(v){u=d.c
u.toString
u=B.dk(q,q,E.dN(u).a.f,q,C.kj,q,q,q,q,q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q)}else u=q
u=B.d(w,q,q,q,q,q,q,q,q,q,u,q,q,q,q,q)
t=B.d(d.a.c.c7(e.d),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
s=B.d_(E.b9A(!1,q,new A.lGg(),q,!1,v),!0,q)
if(o===x){o=new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")
r=d.c
r.toString
o=B.J(q,q,q,new E.j4(F.enY,q,E.dN(r).a.Q,q,AB.kR),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,o,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q)}else o=q
return new B.cV(B.J(q,q,v,E.zL(new A.Fr(24,new B.a6(!0,new B.fK(!0,s,q),q),new G.ay("today-plan-lead-"+x,p)),new A.lGh(d,e),!1,t,u,o),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),new G.ay("plan-"+x,p))},
m7P(d){var x=y.G
x=B.Jv(new B.aV(B.a(d.split(" "),y.s),new A.m86(),x),2,x.l("b7.E"))
return B.v4(x,new A.m7V(),B.ah(x).l("b7.E"),y.N).kP(0)},
mZW(d){var x=0,w=B.ar(y.l),v
var $async$mZW=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(P.vo(B.bT(["packages/polariscope_ui/Archivo",B.a(["packages/polariscope_ui/assets/fonts/Archivo.ttf"],y.s)],y.N,y.a)),$async$mZW)
case 3:v=new A.bRJ(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZW,w)},
c01:function c01(d,e,f){this.c=d
this.d=e
this.a=f},
c0i:function c0i(){var _=this
_.e=_.d=$
_.c=_.a=null},
iFo:function iFo(){},
iFp:function iFp(d){this.a=d},
iFY:function iFY(d){this.a=d},
iFZ:function iFZ(d){this.a=d},
iKS:function iKS(d){this.a=d},
iKd:function iKd(d,e){this.a=d
this.b=e},
iIX:function iIX(d,e){this.a=d
this.b=e},
iIY:function iIY(d,e){this.a=d
this.b=e},
iJ6:function iJ6(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
iGw:function iGw(d,e){this.a=d
this.b=e},
iG3:function iG3(d,e){this.a=d
this.b=e},
iIZ:function iIZ(d,e){this.a=d
this.b=e},
iJ7:function iJ7(d,e){this.a=d
this.b=e},
iJ_:function iJ_(d,e){this.a=d
this.b=e},
iJ0:function iJ0(d,e){this.a=d
this.b=e},
iJ1:function iJ1(d,e){this.a=d
this.b=e},
iJ3:function iJ3(d,e){this.a=d
this.b=e},
iJ4:function iJ4(d,e){this.a=d
this.b=e},
iJ5:function iJ5(d){this.a=d},
iJ9:function iJ9(d){this.a=d},
iJ8:function iJ8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iGv:function iGv(d){this.a=d},
dzX:function dzX(d,e){this.c=d
this.a=e},
c1u:function c1u(d,e,f){this.c=d
this.d=e
this.a=f},
kgS:function kgS(d){this.a=d},
kgI:function kgI(d){this.a=d},
kgJ:function kgJ(d){this.a=d},
lmK:function lmK(d){this.a=d},
lmJ:function lmJ(d){this.a=d},
lm9:function lm9(d){this.a=d},
llV:function llV(d){this.a=d},
lly:function lly(d){this.a=d},
lkA:function lkA(d){this.a=d},
lkz:function lkz(d,e){this.a=d
this.b=e},
lkx:function lkx(){},
llv:function llv(d,e){this.a=d
this.b=e},
lkj:function lkj(d,e){this.a=d
this.b=e},
lky:function lky(d){this.a=d},
lfG:function lfG(d){this.a=d},
lh8:function lh8(){},
liT:function liT(d){this.a=d},
lhA:function lhA(d){this.a=d},
liV:function liV(d){this.a=d},
liW:function liW(d){this.a=d},
lhz:function lhz(){},
liX:function liX(d,e){this.a=d
this.b=e},
lhy:function lhy(d){this.a=d},
liY:function liY(d,e){this.a=d
this.b=e},
lhx:function lhx(d){this.a=d},
lke:function lke(){},
liZ:function liZ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lhw:function lhw(d){this.a=d},
lj_:function lj_(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lhv:function lhv(d,e){this.a=d
this.b=e},
lap:function lap(){},
laq:function laq(d,e){this.a=d
this.b=e},
lar:function lar(d,e,f){this.a=d
this.b=e
this.c=f},
l9J:function l9J(d,e,f){this.a=d
this.b=e
this.c=f},
las:function las(d,e){this.a=d
this.b=e},
lb6:function lb6(d){this.a=d},
lb7:function lb7(){},
lb8:function lb8(d,e,f){this.a=d
this.b=e
this.c=f},
laQ:function laQ(d,e,f){this.a=d
this.b=e
this.c=f},
lb9:function lb9(d,e){this.a=d
this.b=e},
lba:function lba(d,e){this.a=d
this.b=e},
lhj:function lhj(d){this.a=d},
lgU:function lgU(d,e){this.a=d
this.b=e},
lgI:function lgI(d,e){this.a=d
this.b=e},
lgz:function lgz(d){this.a=d},
lga:function lga(d,e){this.a=d
this.b=e},
lgA:function lgA(d,e,f){this.a=d
this.b=e
this.c=f},
lfn:function lfn(d){this.a=d},
le_:function le_(d,e){this.a=d
this.b=e},
ldF:function ldF(d,e){this.a=d
this.b=e},
ldb:function ldb(d,e){this.a=d
this.b=e},
lc0:function lc0(d,e){this.a=d
this.b=e},
ldc:function ldc(d,e){this.a=d
this.b=e},
lc_:function lc_(d,e){this.a=d
this.b=e},
lcI:function lcI(d){this.a=d},
lbZ:function lbZ(d){this.a=d},
lcJ:function lcJ(d,e){this.a=d
this.b=e},
lbY:function lbY(d,e){this.a=d
this.b=e},
lcK:function lcK(d){this.a=d},
lbX:function lbX(d){this.a=d},
lcL:function lcL(d,e){this.a=d
this.b=e},
lcE:function lcE(d,e){this.a=d
this.b=e},
ldZ:function ldZ(d,e){this.a=d
this.b=e},
ldG:function ldG(d,e){this.a=d
this.b=e},
ldH:function ldH(d,e,f){this.a=d
this.b=e
this.c=f},
lcM:function lcM(d){this.a=d},
m4G:function m4G(d){this.a=d},
e4T:function e4T(d,e,f){this.c=d
this.d=e
this.a=f},
bhx:function bhx(d,e,f){this.c=d
this.e=e
this.a=f},
mcP:function mcP(d,e){this.a=d
this.b=e},
mcQ:function mcQ(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mch:function mch(d,e){this.a=d
this.b=e},
mci:function mci(d){this.a=d},
lyq:function lyq(d){this.a=d},
lyg:function lyg(d){this.a=d},
lyh:function lyh(d,e,f){this.a=d
this.b=e
this.c=f},
ls3:function ls3(d){this.a=d},
ls4:function ls4(d,e){this.a=d
this.b=e},
ls5:function ls5(d){this.a=d},
lrV:function lrV(d,e){this.a=d
this.b=e},
lrO:function lrO(d,e){this.a=d
this.b=e},
lrN:function lrN(d){this.a=d},
lyK:function lyK(d){this.a=d},
ltF:function ltF(d){this.a=d},
ltp:function ltp(d,e){this.a=d
this.b=e},
lto:function lto(d,e){this.a=d
this.b=e},
lsW:function lsW(d,e){this.a=d
this.b=e},
ltT:function ltT(d){this.a=d},
lxZ:function lxZ(d){this.a=d},
lxQ:function lxQ(d){this.a=d},
lxR:function lxR(d){this.a=d},
lrl:function lrl(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lrc:function lrc(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lqZ:function lqZ(d,e){this.a=d
this.b=e},
lrb:function lrb(d,e,f){this.a=d
this.b=e
this.c=f},
lr_:function lr_(d,e){this.a=d
this.b=e},
lvU:function lvU(d){this.a=d},
lu7:function lu7(d,e){this.a=d
this.b=e},
lvV:function lvV(d){this.a=d},
lvW:function lvW(d){this.a=d},
lu6:function lu6(d,e){this.a=d
this.b=e},
lvX:function lvX(){},
lvY:function lvY(d){this.a=d},
lv7:function lv7(d,e){this.a=d
this.b=e},
lvZ:function lvZ(d){this.a=d},
lw_:function lw_(d){this.a=d},
lv6:function lv6(d,e){this.a=d
this.b=e},
lxh:function lxh(){},
lw0:function lw0(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
aVp:function aVp(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c9m:function c9m(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jGM:function jGM(d){this.a=d},
jGD:function jGD(d,e){this.a=d
this.b=e},
aU4:function aU4(d,e){this.c=d
this.a=e},
c0z:function c0z(){this.d=$
this.c=this.a=null},
iNF:function iNF(d){this.a=d},
iNy:function iNy(d){this.a=d},
iN3:function iN3(d,e){this.a=d
this.b=e},
iNz:function iNz(d){this.a=d},
iN2:function iN2(d,e){this.a=d
this.b=e},
iNA:function iNA(d){this.a=d},
iN1:function iN1(d,e){this.a=d
this.b=e},
lOw:function lOw(d){this.a=d},
lNS:function lNS(d,e){this.a=d
this.b=e},
lJI:function lJI(){},
lJJ:function lJJ(d){this.a=d},
lJK:function lJK(d){this.a=d},
lJL:function lJL(d,e){this.a=d
this.b=e},
lJM:function lJM(d,e){this.a=d
this.b=e},
lJP:function lJP(d){this.a=d},
lHn:function lHn(d){this.a=d},
lI8:function lI8(d,e,f){this.a=d
this.b=e
this.c=f},
lIK:function lIK(d,e){this.a=d
this.b=e},
lHb:function lHb(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lHo:function lHo(d){this.a=d},
lHp:function lHp(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lKF:function lKF(d){this.a=d},
lKG:function lKG(d){this.a=d},
lKE:function lKE(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lGh:function lGh(d,e){this.a=d
this.b=e},
lGg:function lGg(){},
cb3:function cb3(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
epc:function epc(d,e,f){this.c=d
this.d=e
this.a=f},
lVG:function lVG(){},
lVH:function lVH(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lVA:function lVA(d,e,f){this.a=d
this.b=e
this.c=f},
drJ:function drJ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ixQ:function ixQ(d,e){this.a=d
this.b=e},
ecP:function ecP(d,e){this.c=d
this.a=e},
brI:function brI(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m0C:function m0C(){},
m0k:function m0k(d){this.a=d},
m05:function m05(d){this.a=d},
m06:function m06(d){this.a=d},
m_j:function m_j(d){this.a=d},
m1i:function m1i(d,e){this.a=d
this.b=e},
m1u:function m1u(d,e,f){this.a=d
this.b=e
this.c=f},
lYu:function lYu(d,e,f){this.a=d
this.b=e
this.c=f},
lZW:function lZW(d){this.a=d},
lYH:function lYH(d){this.a=d},
lYJ:function lYJ(d){this.a=d},
lYI:function lYI(d){this.a=d},
m86:function m86(){},
m7V:function m7V(){},
aWh:function aWh(d,e){this.c=d
this.a=e},
DS:function DS(d,e,f){this.c=d
this.d=e
this.a=f},
Fr:function Fr(d,e,f){this.c=d
this.d=e
this.a=f},
bmo:function bmo(d,e){this.c=d
this.a=e},
jNz:function jNz(d){this.a=d},
bRJ:function bRJ(d,e){this.c=d
this.a=e},
eel:function eel(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kPy:function kPy(d){this.a=d},
kPx:function kPx(d,e){this.a=d
this.b=e},
kPw:function kPw(d){this.a=d},
kPv:function kPv(d){this.a=d},
cmJ:function cmJ(d,e){this.c=d
this.a=e},
nfe(d,e,f,g,h,i){return new E.a6p(g,i,d,h,!0,e,f,null)}},F,E,K,D,S,As,N,At,Au,Q,Y,R,T,A5,Av,H,Aw,A6,O,A7,A8,Ax,V,A9,Aa,W,Ay,Az,AA,Ab,P,AB,Ac,A1,Ad,Ae,A2,AC,AD,Af,Ag,AE,L,I,M,AF,AG,AH,AI,AJ,AK,Ah,AL,Z,AM,A3,Ai,A_,AN,AO,AP,AQ,AR
J=c[1]
B=c[0]
C=c[2]
Aj=c[1058]
Ak=c[790]
Al=c[558]
A0=c[736]
Am=c[372]
A4=c[168]
G=c[362]
An=c[379]
Ao=c[409]
X=c[361]
U=c[735]
Ap=c[355]
Aq=c[1135]
Ar=c[897]
A=a.updateHolder(c[51],A)
F=c[1145]
E=c[82]
K=c[928]
D=c[246]
S=c[241]
As=c[185]
N=c[991]
At=c[235]
Au=c[326]
Q=c[192]
Y=c[280]
R=c[413]
T=c[387]
A5=c[453]
Av=c[222]
H=c[988]
Aw=c[563]
A6=c[630]
O=c[393]
A7=c[506]
A8=c[477]
Ax=c[562]
V=c[221]
A9=c[994]
Aa=c[178]
W=c[211]
Ay=c[1023]
Az=c[356]
AA=c[1021]
Ab=c[1022]
P=c[348]
AB=c[999]
Ac=c[330]
A1=c[373]
Ad=c[218]
Ae=c[997]
A2=c[385]
AC=c[1044]
AD=c[255]
Af=c[564]
Ag=c[315]
AE=c[210]
L=c[365]
I=c[360]
M=c[382]
AF=c[276]
AG=c[237]
AH=c[229]
AI=c[990]
AJ=c[320]
AK=c[162]
Ah=c[273]
AL=c[1030]
Z=c[769]
AM=c[638]
A3=c[540]
Ai=c[1043]
A_=c[1041]
AN=c[1042]
AO=c[219]
AP=c[163]
AQ=c[1046]
AR=c[173]
A.c01.prototype={
p(){return new A.c0i()}}
A.c0i.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new I.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new I.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
m(){var x=this.gee(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
cj7(){var x=this,w=null,v=x.a
if(v.c.a.c.jF(v.d).length===0)return E.aAZ(C.aD,F.eoq,w,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w)
v=x.a
return new S.qL(v.c.a.c,v.d,new A.iFo(),new A.iFp(x),new B.a1i(20,4,12),w)},
cj8(){return new AE.t8(new A.iFY(this),new A.iFZ(this),null)},
cf(){var x=0,w=B.ar(y.H),v=this
var $async$cf=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cI(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fg(null)
return B.ap(null,w)}})
return B.aq($async$cf,w)},
h(d){return new B.bx(new A.iKS(this),null,this.a.c.a.c,null)}}
A.dzX.prototype={
h(d){var x=null,w=E.dN(d).a
return new P.os(x,new B.ad(new B.ai(w.b,x,new B.c7(new B.au(w.w,1,C.O,-1),C.p,C.p,C.p),x,x,x,x,C.V),C.S,new B.n(new B.K(0,8,0,8+Math.ceil(B.a2(d,C.bc,y.w).w.r.d)),this.c,x),x),x)}}
A.c1u.prototype={
h(d){return E.Tl(this.d,!0,null,null,null,this.c)}}
A.e4T.prototype={
h(d){var x=null
if(!this.c)return this.d
return new B.ad(new B.ai(x,x,new B.iS(C.p,C.p,new B.au(E.dN(d).a.w,1,C.O,-1),C.p),x,x,x,x,C.V),C.cL,this.d,x)}}
A.bhx.prototype={
h(d){return new B.n(new B.K(0,this.c?0:6,0,0),new E.LC(this.e,A2.b1,null),null)}}
A.aVp.prototype={
p(){return new A.c9m(this.$ti.l("c9m<1>"))}}
A.c9m.prototype={
h(d){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c,m=y.p,l=B.a([],m)
for(x=p.$ti,w=G.a_(p.a.d,0,x.c),v=J.P(w.a),w=w.b,u=new G.a0(v,w),x=x.l("Tn<1>");u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Y())
s=t.b
r=B.a([],m)
if(t.a>0)r.push(Z.ed)
q=p.d
if(q===$)q=p.d=p.a.f
r.push(new E.Tn(s,q,new A.jGM(p),o,new B.N(p.a.e.$1(s),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,x))
C.d.D(l,r)}return B.J(o,o,o,B.h(l,C.v,o,C.b,C.f,0,C.c),!0,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o)}}
A.aU4.prototype={
p(){return new A.c0z()}}
A.c0z.prototype={
gc3(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dp()
v=S.uk(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc3()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bx(new A.iNF(this),null,this.gc3(),null)}}
A.cb3.prototype={
h(d){var x=null,w=E.dN(d),v=w.a,u=this.c,t=this.d,s=w.b,r=B.d(u,x,x,2,x,x,x,x,x,x,s.r.u(v.f),x,x,x,x,x)
return new E.LC(B.J(x,x,x,E.zL(x,this.e,!1,B.d(t,x,x,2,x,x,x,x,x,x,s.b.u(v.e),x,x,x,x,x),r,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,u+", "+t,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),A2.b1,x)}}
A.epc.prototype={
h(d){var x=null,w=E.dN(d),v=w.a,u=$.dp(),t=B.U(B.an(u),B.aw(u),B.aG(u)+(1-B.b5(u)),0,0,0,0),s=C.q.ct(C.d.aM(this.d,480,new A.lVG())+479,480)*480,r=w.b.r
return new E.LC(B.h(B.a([B.d(this.c.aY(s),x,x,x,x,x,x,x,x,x,r.u(v.f),x,x,x,x,x),Z.ed,I.R(new G.a5(new A.lVH(this,t,r,s,v),x),1)],y.p),C.k,x,C.b,C.j,0,C.c),Ak.ni,N.iO)}}
A.drJ.prototype={
h(d){return new G.a5(new A.ixQ(this,E.dN(d).a),null)}}
A.ecP.prototype={
h(d){var x=null,w=E.dN(d).a
return new B.ad(new B.ai(w.cx,x,x,x,x,x,x,C.bD),C.S,B.b8(B.Q(new E.j4(this.c,16,w.x,!1,x),x,x),28,x),x)}}
A.brI.prototype={
gfh(){var x=this.d
return x===$?this.d=As.zK(new A.m0C()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.S()},
cI(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cI=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghY())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.n40(new A.m0k(r),p,y.y),$async$cI)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jy()
v=p
s=[1]
x=4
break
s.push(5)
x=4
break
case 3:s=[2]
case 4:u=2
r.r=!1
x=s.pop()
break
case 5:case 1:return B.ap(v,w)
case 2:return B.ao(t.at(-1),w)}})
return B.aq($async$cI,w)},
bw(d){return this.bmK(d)},
bmK(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bw=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cI(),$async$bw)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fg(null)
x=6
return B.ae($.aE.gpp(),$async$bw)
case 6:case 5:if(u.c!=null)u.a.c.fc(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bw,w)},
ed(){var x=0,w=B.ar(y.H),v=this,u
var $async$ed=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bw(H.bj),$async$ed)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fc(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ed,w)},
du(d){return this.cHt(d)},
cHt(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$du=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cI(),$async$du)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fg(d)
return B.ap(null,w)}})
return B.aq($async$du,w)},
hl(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===H.d7){v=v.as
v=(v==null?w:v.ghY())===!0&&x.a.c.jy()}else v=u
else v=u
else v=u
if(v){Av.wr()
v=x.gfh()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n43(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
i8(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r)return
x=q.c
x.toString
o=new D.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.e)
for(v=0;v<4;++v){u=H.bJ[v]
t=new D.e(q.a.c.b.b)
s=u.a
w.push(new E.GX([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],new A.m1i(q,u),new E.j4(F.aIC[s],p,p,p,p),p,C.ap,p))}w.push(new E.GX(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.ltx(q),K.xz,p,C.ap,p))
w.push(new E.GX(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.gip(),F.aY0,p,C.ap,p))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=Q.et()
w.push(new E.GX(t,q.gic(),F.aXZ,p,C.ap,Y.ie(s,new B.cH(C.cT,!Q.et(),!1,!1,r,C.aO),!0)))}E.csu(x,w,o)},
r7(d,e,f,g){var x=null
return E.cX0(E.LD(g,new E.j4(d,x,x,x,x),f,x,e,!1),e)},
GG(d,e,f){return this.r7(d,e,f,!1)},
giB(){var x,w,v,u=this,t="Commands",s=u.c
s.toString
s=B.a2(s,C.aa,y.w).w
x=u.gkT()
w=u.a
if(s.a.a<600)s=u.r7(K.ZH,new D.e(w.c.b.b).j(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),x,!0)
else{s=new D.e(w.c.b.b).j(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=Q.et()
x=u.r7(F.eob,s+"  "+Y.ie(w,new B.cH(C.fa,!Q.et(),!1,!1,v,C.aO),!0),x,!0)
s=x}return s},
r9(d,e,f){var x=null,w=B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),v=this.c
v.toString
return G.er(!0,B.h(B.a([E.nf4(f,x,w,B.a2(v,C.aa,y.w).w.a.a<600?16:24),I.R(e,1)],y.p),C.k,x,C.b,C.j,0,C.c),!0,!1,C.H,!0,!0)},
UU(d,e){return this.r9(d,e,C.aD)},
Aq(d,e){return new G.a5(new A.m1u(this,e,d),null)},
Ap(d){return this.Aq(d,1136)},
ayq(d,e){return new G.a5(new A.lYu(this,e,d),null)},
jR(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.aAZ(B.a([E.kn(B.d(P.T(v).ghV(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,s.gdV(),!1)],y.p),F.eot,x,w,K.ZI)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=y.p
w=B.a([],x)
for(u=0;u<4;++u){v=B.a([],x)
if(u>0)v.push(T.ar)
v.push(F.eoP)
C.d.D(w,v)}s=B.J(t,t,t,B.h(w,C.k,t,C.b,C.j,0,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bx(new A.lZW(this),null,this.a.c,null)}}
A.aWh.prototype={
h(d){var x=null,w=E.dN(d)
return new B.n(F.cls,B.J(x,x,x,B.d(this.c,x,x,2,x,x,x,x,x,x,w.b.r.yt(w.a.f,0.8),x,x,x,x,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),x)}}
A.DS.prototype={
Bk(d){var x,w,v,u,t,s=y.p,r=B.a([],s)
for(x=G.a_(this.d,0,y.l),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
t=B.a([],s)
if(u.a>0)t.push(K.aXM)
t.push(u.b)
C.d.D(r,t)}return new E.LC(B.h(r,C.k,null,C.b,C.f,0,C.c),A2.b1,d)},
a0X(){return this.Bk(null)},
h(d){var x=B.a([],y.p),w=this.c
if(w!=null)x.push(new A.aWh(w,null))
x.push(this.a0X())
return B.h(x,C.k,null,C.b,C.j,0,C.c)}}
A.Fr.prototype={
h(d){var x=this.c
return new B.t(new B.C(x,1/0,x,1/0),B.Q(this.d,1,1),null)}}
A.bmo.prototype={
h(d){var x,w=null,v=E.dN(d).a,u=C.q.a5(C.d.ei(H.bh,new A.jNz(this)),3)
A:{if(0===u){x=v.x
break A}if(1===u){x=v.z
break A}x=v.Q
break A}return new B.ad(new B.ai(x,w,w,B.b3(4),w,w,w,C.V),C.S,Ar.a0l,w)}}
A.bRJ.prototype={
p(){return new A.eel(new B.al(null,y.t))}}
A.eel.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oK()
w=S.uz(x,v.a.c,$.obv())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bx(new A.kPy(this),null,this.gfw().b,null)}}
A.cmJ.prototype={
p(){var x=null,w=y.z
return new A.brI(new I.cC(M.bw,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["~(k0)","A(ha)","OV(c)","bX<~>()","~(ew?)","hu(c,C)","~()","aAM(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b9(c,cC,~()?)","kc<a8?>(c,b?)","eC(c,C)","~(en)","zG<~>(fD)","a5(c,b?)","kd<l>(c,C)","a_m<~>(b(c))","aAY()","yq(c,C)","bhx(c,x)","aB2(c,cm)","fg(c)","~(el)","~(ek)","aU4(c)","~(eT)","l(ef)","~(ef)","l(r,ff)","DS(c,iF<aX>)","b9(c,C)","a6s(b)","hn(c,b?)"])
A.iFo.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,E.dN(d).b.r.u(E.dN(d).a.f),C.a1,x,x,x,x)},
$S:59}
A.iFp.prototype={
$2(d,e){var x=e.a.a,w=x[2],v=w==="maya"?L.cg:L.f0,u=this.a.a.c.a.c,t=u.b.b
t=D.aW(x[5],t)
w=u.cZ(w)
u=x[0]
return E.cWF(null,e.c,w,v,x[3],t,u)},
$S:z+7}
A.iFY.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mo(x.d,d)},
$S:1}
A.iFZ.prototype={
$3(d,e,f){var x=null,w=this.a
return I.D(B.a([I.R(E.OX(C.ap,!1,e,!0,x,x,x,new D.e(w.a.c.a.c.b.b).j("Write a comment","\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627","\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f","Kommentar schreiben"),x,x,x,4,1,!1,x,x,x,x),1),E.C9(!1,B.d(new D.e(w.a.c.a.c.b.b).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,f)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+8}
A.iKS.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.iKd(x,v),null,v,null)},
$S:12}
A.iKd.prototype={
$2(a7,a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2=this.b,a3=a2.b,a4=a2.c?a2.jl(new D.e(this.a.a.c.a.c.b.b)):C.dE,a5=this.a,a6=a5.a.c.c
a6.toString
a6=B.S(a6,C.z)
a6=a6==null?e:a6.gR()
a6=(a6==null?C.x:a6).a_(15)
x=a5.a.c.a.c
w=x.x===H.h8
v=E.nf5(a3.a,e,K.ME)
x=new D.e(x.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
x=E.OX(C.ap,!1,a5.gee(),!0,a4.v(0,"title"),e,e,e,e,x,e,1,e,!1,new A.iIX(a5,a2),e,e,e)
u=new D.e(a5.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.OX(C.ap,!1,a5.giP(),!0,e,e,e,e,e,u,e,7,3,!1,new A.iIY(a5,a2),e,e,e)
t=new D.e(a5.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
s=B.U(2020,1,1,0,0,0,0)
r=B.U(2040,12,31,0,0,0,0)
r=E.nGp($.dp(),a4.v(0,"due"),s,t,r,a2.gqJ(),a3.f)
t=new D.e(a5.a.c.a.c.b.b).j("Estimate (minutes)","\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642","\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09","Sch\xe4tzung (Minuten)")
t=E.nGw(a4.v(0,"estimate"),t,480,5,new A.iIZ(a2,a3),e,5,a3.r)
s=a5.a.c.a.c.b.b
q=new D.e(s).j(d,a0,"\u512a\u5148\u5ea6",a1)
s=new D.e(s).j(d,a0,"\u512a\u5148\u5ea6",a1)
p=B.a([],y.q)
for(o=y.R,n=0;n<3;++n){m=N.j5[n]
l=new D.e(a5.a.c.a.c.b.b)
p.push(new E.wS(m,[l.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),l.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),l.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][m.a],o))}o=new D.e(a5.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
l=y.p
k=B.a([],l)
for(j=a3.x.a,n=0;n<3;++n){i=H.hR[n]
h=new D.e(a5.a.c.a.c.b.b)
k.push(new E.a6m([h.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),h.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),h.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],j.k(0,i),new A.iJ_(a2,i),e))}k=Ag.hX(k,M.av,C.w,8,8)
j=a3.y
h=a5.a.c.a.c.b.b
g=a3.z
h=B.a([new B.cV(B.J(e,e,j,E.zL(e,new A.iJ0(a2,a3),!1,e,B.d(new D.e(h).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),new B.a6(!0,new B.fK(!0,E.b9A(!1,e,new A.iJ1(a2,a3),e,!1,j),e),e)),!1,e,e,e,e,e,!1,e,!1,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,C.o,e),e),new B.cV(B.J(e,e,e,E.zL(e,new A.iJ3(a2,a3),!1,e,B.d(new D.e(h).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),new B.a6(!0,new B.fK(!0,E.nGF(e,new A.iJ4(a2,a3),g),e),e)),!1,e,e,e,e,e,!1,e,!1,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,g,e,e,C.o,e),e)],l)
if(g){j=a3.Q
h.push(new B.n(new B.K(6,6,6,6),E.nfh(e,new D.e(a5.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),new A.iJ5(a2),new P.ew(C.q.ct(j,60),C.q.a5(j,60),0)),e))}f=B.a([new B.a7(C.F,e,e,v,e),x,u,new G.a5(new A.iJ6(a5,a6/15,a3,a4,a2),e),r,t,new A.c1u(q,new E.a_n(p,a3.w,new A.iJ7(a2,a3),!0,s,e,y.W),e),new A.c1u(o,k,e),new A.DS(e,h,e)],l)
a6=B.d(new D.e(a5.a.c.a.c.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
a6=E.nf4(C.aD,E.LD(!0,K.aY1,a5.giv(),e,P.T(a7).gdw(),!1),a6,20)
x=a5.a.c
v=I.R(x.Aq(new A.iJ8(a5,a3,w,f),640),1)
if(w)a2=a5.cj8()
else{u=x.c
u.toString
t=Q.et()
t=Y.ie(u,new B.cH(C.cT,!Q.et(),!1,!1,t,C.aO),!0)
a2=a2.ghY()?a5.a.c.gic():e
t=E.cX0(E.C9(!1,B.d(new D.e(a5.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),F.aXZ,!1,e,a2),t)
a2=t}return I.pM(!1,B.h(B.a([a6,v,new A.dzX(x.ayq(a2,640),e)],l),C.k,e,C.b,C.j,0,C.c),new A.iJ9(a5),y.f)},
$S:z+9}
A.iIX.prototype={
$1(d){return this.b.oX(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iIY.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iJ6.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=e.b
if(l>=560&&n.b<1.2)l=(l-10)/2
x=n.a
w=new D.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
v=n.c
u=y.s
t=B.a([],u)
for(s=0;s<3;++s)t.push(H.bh[s].a)
r=n.d
q=n.e
p=y.N
t=E.nf7(x.a.c.a.c.gkX(),r.v(0,"project"),m,w,new A.iGw(q,v),t,!0,v.d,p)
w=x.a.c.a.c.b.b
o=new D.e(w).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
w=new D.e(w).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
u=B.a([],u)
for(s=0;s<5;++s)u.push(H.bS[s].a)
return I.bd(M.L,B.a([new B.u(l,m,t,m),new B.u(l,m,E.nf7(x.a.c.a.c.gkU(),r.v(0,"assignee"),w,o,new A.iG3(q,v),u,!0,v.e,p),m)],y.p),M.av,C.w,M.L,12,10,m)},
$S:z+10}
A.iGw.prototype={
$1(d){var x=this.a
x.b=this.b.oH(d)
x.W()
return null},
$S:1}
A.iG3.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iIZ.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oD(C.i.a3(d))
x.W()}},
$S:91}
A.iJ7.prototype={
$1(d){var x=this.a
x.b=this.b.oG(d)
x.W()
return null},
$S:z+11}
A.iJ_.prototype={
$1(d){return this.a.na(this.b)},
$S:3}
A.iJ0.prototype={
$0(){var x=this.a,w=this.b
x.b=w.n3(!w.y)
x.W()
return null},
$S:0}
A.iJ1.prototype={
$1(d){var x=this.a
x.b=this.b.n3(d===!0)
x.W()
return null},
$S:23}
A.iJ3.prototype={
$0(){var x=this.a,w=this.b
x.b=w.ni(!w.z)
x.W()
return null},
$S:0}
A.iJ4.prototype={
$1(d){var x=this.a
x.b=this.b.ni(d)
x.W()
return null},
$S:3}
A.iJ5.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=x.b.oI(d.a*60+d.b)
x.W()}},
$S:z+4}
A.iJ9.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.iJ8.prototype={
$1(d){var x,w,v=this,u=v.a,t=u.a.c.a.c,s=t.b.b,r=new D.e(s).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),q=y.p
r=B.a([new E.a6q(B.a([new E.a_o(new D.e(s).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details")),new E.a_o(new D.e(s).pL(t.jF(v.b.a).length))],y.g),u.a.c.a.c.x.a,new A.iGv(u),r,null),R.l],q)
if(v.c)r.push(u.cj7())
else for(u=G.a_(v.d,0,y.l),t=J.P(u.a),u=u.b,s=new G.a0(t,u);s.B();){x=s.c
x=x>=0?new B.v(u+x,t.gF()):B.M(B.Y())
w=B.a([],q)
if(x.a>0)w.push(R.l)
w.push(x.b)
C.d.D(r,w)}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:367}
A.iGv.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=AL.lo[d]
x.W()
return null},
$S:2}
A.kgS.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d))},
$S:4}
A.kgI.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:4}
A.kgJ.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:4}
A.lmK.prototype={
$1(d){var x=this.a.f.gbd()
return x==null?null:x.iS()},
$S:96}
A.lmJ.prototype={
$1(d){return Ap.zH(new A.lm9(this.a),C.ac,null,C.ac,y.H)},
$S:z+12}
A.lm9.prototype={
$3(d,e,f){var x=this.a
return new B.bx(new A.llV(x),null,x.a.c,null)},
$S:252}
A.llV.prototype={
$2(d,e){return new G.a5(new A.lly(this.a),null)},
$S:z+13}
A.lly.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return V.vY(new A.llv(w,x),new A.lkx(),new A.lky(w),new A.lkz(w,x),464,new A.lkA(w),v,null,y.N)},
$S:z+14}
A.lkA.prototype={
$1(d){if(d==null)this.a.a.c.fg(null)},
$S:63}
A.lkz.prototype={
$1(d){var x=this.a,w=this.b
return x.gfh().rF(new A.e4T(w,A.oB4(x),null),w)},
$S:7}
A.lkx.prototype={
$1(d){return E.nfb(d,null,y.H)},
$S:z+15}
A.llv.prototype={
$2(d,e){var x=this.a
return x.gfh().rt(new G.a5(new A.lkj(e,x),null),this.b)},
$S:85}
A.lkj.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c01(this.b,x,new G.ay(x,y.O))}return x},
$S:10}
A.lky.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
t=t.y===N.eq&&t.gjo().length!==0
x=u.a.c.b.b
w=B.d(new D.e(x).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return u.UU(s,A.oHh(AF.oY(E.aAZ(C.aD,F.eoi,B.d(new D.e(x).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w,v),!1,!1,!1,t)))},
$S:7}
A.lfG.prototype={
$0(){return A.nQQ(this.a)},
$S:0}
A.lh8.prototype={
$1(d){return d.lm()},
$S:z+0}
A.liT.prototype={
$1(d){var x=this.a.a.c
new A.lhA(d).$1(x.c)
x.W()
return null},
$S:1}
A.lhA.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.liV.prototype={
$0(){return this.a.a.c.p_()},
$S:0}
A.liW.prototype={
$1(d){var x=this.a.a.c
new A.lhz().$1(x.c)
x.W()
return null},
$S:3}
A.lhz.prototype={
$1(d){return d.a=N.fn},
$S:z+0}
A.liX.prototype={
$1(d){var x=this.a.a.c
new A.lhy(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lhy.prototype={
$1(d){var x=B.aS(d.d,y.N)
x.az(0,this.a)
return d.d=x},
$S:z+0}
A.liY.prototype={
$1(d){var x=this.a.a.c
new A.lhx(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lhx.prototype={
$1(d){var x=B.aS(d.e,y.N)
x.az(0,this.a)
return d.e=x},
$S:z+0}
A.lke.prototype={
$1(d){var x,w,v,u,t,s=y.p,r=B.a([],s)
for(x=G.a_(d,0,y.l),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
t=B.a([],s)
if(u.a>0)t.push(U.jd)
t.push(u.b)
C.d.D(r,t)}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:60}
A.liZ.prototype={
$1(d){var x=this,w=B.aL(x.b,y.l)
w.push(x.c.jR(new A.lhw(x.d)))
return x.a.$1(w)},
$S:90}
A.lhw.prototype={
$0(){return this.a},
$S:z+16}
A.lj_.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=this,o=null,n=e.b,m=p.a,l=m.c
l.toString
x=y.w
w=Math.floor(Math.max(0,Math.min(n-2*(B.a2(l,C.aa,x).w.a.a<600?16:24),640)))
l=m.c
l.toString
l=B.a2(l,C.aa,x).w.a.a<600?16:24
v=m.c
v.toString
if(B.a2(v,C.aa,x).w.a.a<600)v=8
else{v=m.c
v.toString
v=B.a2(v,C.aa,x).w.a.a<600?16:24}u=m.c
u.toString
u=B.a2(u,C.aa,x).w.a.a<600?16:24
t=m.c
t.toString
if(B.a2(t,C.aa,x).w.a.a<600)t=16
else{t=m.c
t.toString
t=B.a2(t,C.aa,x).w.a.a<600?16:24}s=m.c
s.toString
x=B.a2(s,C.bc,x).w
s=B.aL(p.c,y.l)
r=p.d
q=r.length
if(q===0)s.push(p.e)
else s.push(new A.aWh(new D.e(m.a.c.b.b).oo(q),o))
q=y.p
return AJ.t9(0,o,C.m,o,C.u,o,M.h6,o,o,o,!1,o,C.y,!1,B.a([new I.Cl(new B.af(l,v,n-u-w,t+x.r.d),new AK.LZ(B.a([new AO.ob(p.b.$1(s),o),AP.Jl(new A.lhv(r,m),r.length,o)],q),o),o)],q))},
$S:z+17}
A.lhv.prototype={
$2(d,e){var x=this.a[e]
return new A.bhx(e===0,A.ozR(this.b,x),new G.ay("task-well-row-"+x.a,y.O))},
$S:z+18}
A.lap.prototype={
$1(d){},
$S:23}
A.laq.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mC(v.a):x.du(v)},
$S:0}
A.lar.prototype={
$0(){var x=this.a,w=this.b
return A.bq_(x,w,new A.l9J(x,w,this.c))},
$S:0}
A.l9J.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.las.prototype={
$0(){return A.nQE(this.a,this.b)},
$S:0}
A.lb6.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.lb7.prototype={
$1(d){return d.y},
$S:z+1}
A.lb8.prototype={
$0(){var x=this.a,w=this.b
return A.bq_(x,w,new A.laQ(x,w,this.c))},
$S:0}
A.laQ.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.lb9.prototype={
$0(){return A.ejB(this.a,this.b)},
$S:0}
A.lba.prototype={
$0(){return A.nQE(this.a,this.b)},
$S:0}
A.lhj.prototype={
$2(d,e){var x=this.a
return E.cX0(E.LD(!0,F.eom,e.e,null,x,!1),x)},
$S:z+19}
A.lgU.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oL(this.b),u=w.gfh(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n43(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lgI(w,v))},
$S:0}
A.lgI.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.lgz.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=H.bh[w]
t.push(new E.OW(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.Fr(24,new A.bmo(v.a,u),u),u,new A.lga(d,v),!1,u))}return B.h(t,C.k,u,C.b,C.f,0,C.c)},
$S:181}
A.lga.prototype={
$0(){B.aB(this.a,!1).aR(this.b.a)
return null},
$S:0}
A.lgA.prototype={
$0(){return this.a.a.c.oA(this.b,this.c)},
$S:0}
A.lfn.prototype={
$0(){return A.lbf(this.a)},
$S:9}
A.le_.prototype={
$1(d){return new AD.fg(new A.ldF(this.a,this.b),null)},
$S:z+20}
A.ldF.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=this.b,l=m.c
l.toString
l=B.S(l,C.z)
l=l==null?n:l.gR()
l=(l==null?C.x:l).a_(15)
x=new D.e(m.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
w=this.a
v=w.a
u=B.a([],y.D)
for(t=y.Q,s=0;s<3;++s){r=N.iX[s]
q=new D.e(m.a.c.b.b)
u.push(new E.AU(r,[q.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),q.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),q.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][r.a],t))}x=E.h2P(u,x,new A.ldb(w,e),v,y.A)
v=new D.e(m.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
u=w.b
t=B.a([],y.M)
for(q=y.P,s=0;s<3;++s){r=N.j0[s]
p=new D.e(m.a.c.b.b)
t.push(new E.AU(r,[p.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),p.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),p.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][r.a],q))}q=y.p
u=B.a([x,E.h2P(t,v,new A.ldc(w,e),u,y.d)],q)
v=m.c
v.toString
v=B.S(v,C.z)
x=v==null?n:v.gR()
x=(x==null?C.x:x).a_(15)
v=new D.e(m.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
t=y.s
p=B.a([],t)
for(s=0;s<3;++s)p.push(H.bh[s].a)
o=y.N
p=E.nf6(n,n,new A.lcI(m),v,new A.lcJ(w,e),p,w.c,o)
v=new D.e(m.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
t=B.a([],t)
for(s=0;s<5;++s)t.push(H.bS[s].a)
return B.h(B.a([new W.hI(u,160*(l/15),10,n),R.l,new W.hI(B.a([p,E.nf6(n,n,new A.lcK(m),v,new A.lcL(w,e),t,w.d,o)],q),160*(x/15),10,n)],q),C.k,n,C.b,C.f,0,C.c)},
$S:125}
A.ldb.prototype={
$1(d){return this.b.$1(new A.lc0(this.a,d))},
$S:z+21}
A.lc0.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ldc.prototype={
$1(d){return this.b.$1(new A.lc_(this.a,d))},
$S:z+22}
A.lc_.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lcI.prototype={
$1(d){var x=this.a.a.c.b.b
return D.aW(C.d.jg(H.bh,new A.lbZ(d)).b,x)},
$S:11}
A.lbZ.prototype={
$1(d){return d.a===this.a},
$S:94}
A.lcJ.prototype={
$1(d){return this.b.$1(new A.lbY(this.a,d))},
$S:17}
A.lbY.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lcK.prototype={
$1(d){var x=this.a.a.c.b.b
return D.aW(C.d.jg(H.bS,new A.lbX(d)).b,x)},
$S:11}
A.lbX.prototype={
$1(d){return d.a===this.a},
$S:94}
A.lcL.prototype={
$1(d){return this.b.$1(new A.lcE(this.a,d))},
$S:17}
A.lcE.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ldZ.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.aAL(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.ldG(w,d),!1),E.C9(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ldH(this.a,w,d))],y.p)},
$S:187}
A.ldG.prototype={
$0(){A.nQQ(this.a)
this.b.$0()},
$S:0}
A.ldH.prototype={
$0(){var x=this.b.a.c
new A.lcM(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lcM.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m4G.prototype={
$2(d,e){var x=null
return I.a3(new B.t(new B.C(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+5}
A.mcP.prototype={
$1(d){return this.a.aR(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mcQ.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mch(d,u.e))
if(r==null)r=C.aD
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cw(r)
if(v.gag(r)>1)C.d.D(w,v.qh(r,v.gag(r)-1))
w.push(E.aAL(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.mci(d),!1))
if(v.gf8(r))w.push(v.gb6(r))
return new E.OV(s,x,w,t)},
$S:z+2}
A.mch.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mci.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lyq.prototype={
$1(d){var x,w,v,u,t=null,s=d>=760,r=this.a,q=new D.e(r.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p=B.a([],y.g)
for(x=0;x<2;++x){w=A9.eL[x]
v=new D.e(r.a.c.b.b)
p.push(new E.a_o([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a]))}u=new E.a6q(p,r.a.c.w.a,new A.lyg(r),q,t)
q=y.p
p=B.a([],q)
if(s)p.push(I.D(B.a([I.R(u,1),A6.kh,new B.u(320,t,A.nRg(r),t)],q),C.h,t,C.b,C.j,0,t,t))
else C.d.D(p,B.a([u,R.l,A.nRg(r)],q))
p.push(R.l)
p.push(r.jR(new A.lyh(r,d,s)))
return B.h(p,C.k,t,C.b,C.j,0,C.c)},
$S:367}
A.lyg.prototype={
$1(d){var x=this.a.a.c
x.w=A9.eL[d]
x.W()
return null},
$S:2}
A.lyh.prototype={
$0(){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.a.c.w
A:{if(AI.O2===o){x=A.oy0(p)
w=A.oy8(p)
if(this.c){v=B.aL(A.nPs(p),y.l)
if(x!=null)v.push(x)
u=p.c
u.toString
u=B.S(u,C.z)
u=u==null?q:u.gR()
u=(u==null?C.x:u).a_(15)
t=p.c
t.toString
t=B.S(t,C.z)
t=t==null?q:t.gR()
t=(t==null?C.x:t).a_(15)
s=y.p
s=B.a([new W.hI(v,150*(u/15),16,q),O.b0,new W.hI(B.a([w,A.nOQ(p,264)],s),300*(t/15),16,q)],s)
p=s}else{v=A.nPs(p)
u=p.c
u.toString
u=B.S(u,C.z)
u=u==null?q:u.gR()
t=y.p
u=B.a([new W.hI(v,150*((u==null?C.x:u).a_(15)/15),16,q),O.b0,w,O.b0],t)
if(x!=null)C.d.D(u,B.a([x,O.b0],t))
u.push(A.nOQ(p,220))
p=u}p=B.h(p,C.k,q,C.b,C.j,0,C.c)
break A}r=H.DV===o
if(r&&this.c){p=I.D(B.a([I.R(A.nRd(p),2),A3.eo,I.R(A.nRa(p,!0),3)],y.p),C.v,q,C.b,C.j,0,q,q)
break A}if(r){p=B.h(B.a([A.nRd(p),O.b0,A.nRa(p,!1)],y.p),C.k,q,C.b,C.j,0,C.c)
break A}p=q}return p},
$S:43}
A.ls3.prototype={
$0(){return this.a.a.c.jV(-1)},
$S:0}
A.ls4.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.c
s.toString
s=E.dN(s)
x=t.c
x.toString
w=s.b.e.u(E.dN(x).a.e)
t=t.a.c
v=new D.e(t.b.b).p6(t.Q,!0)
t=this.b
return B.d(A4.Ao(d,t,w)<=e.b?t:C.A.k8(v," \u2013 "," \u2013\n"),u,u,u,u,u,u,u,u,u,w,C.a1,u,u,u,u)},
$S:100}
A.ls5.prototype={
$0(){return this.a.a.c.jV(1)},
$S:0}
A.lrV.prototype={
$1(d){var x=this.a.a.c
return new D.e(x.b.b).aY(x.hp(this.b)[B.b5(d)-1])},
$S:193}
A.lrO.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:113}
A.lrN.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:92}
A.lyK.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:4}
A.ltF.prototype={
$0(){return A.lsI(this.a)},
$S:9}
A.ltp.prototype={
$1(d){return new A.aU4(this.a.a.c,this.b)},
$S:z+23}
A.lto.prototype={
$1(d){var x=null
return B.a([E.C9(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),K.xz,!1,x,new A.lsW(this.a,d))],y.p)},
$S:192}
A.lsW.prototype={
$0(){var x=this.a.gbd()
x=x==null?null:x.a.c.oy(x.gc3())
if(x===!0)this.b.$1(!0)},
$S:0}
A.ltT.prototype={
$0(){return A.lxs(this.a)},
$S:9}
A.lxZ.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.OV(B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,B.a([E.aAL(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lxQ(d),!1),E.C9(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lxR(d))],y.p),x)},
$S:z+2}
A.lxQ.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.lxR.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.lrl.prototype={
$0(){return this.blS()},
blS(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.ae(A.mbS(new A.lrb(p,u,r),new A.lrc(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lrc.prototype={
$1(d){var x=this,w=x.f
return new A.aVp(x.b,x.c,x.d,x.e,new A.lqZ(x.a,w),null,w.l("aVp<0>"))},
$S(){return this.f.l("aVp<0>(c)")}}
A.lqZ.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lrb.prototype={
$1(d){var x=null
return B.a([E.C9(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lr_(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lr_.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lvU.prototype={
$1(d){var x=this.a
new A.lu7(x,d).$0()
x.W()
return null},
$S:z+24}
A.lu7.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lvV.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vr(d)},
$S:4}
A.lvW.prototype={
$1(d){var x=this.a
new A.lu6(x,d).$0()
x.W()
return null},
$S:8}
A.lu6.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lvX.prototype={
$1(d){return d.c},
$S:z+25}
A.lvY.prototype={
$1(d){var x=this.a
new A.lv7(x,d).$0()
x.W()
return null},
$S:z+26}
A.lv7.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lvZ.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:z+27}
A.lw_.prototype={
$1(d){var x=this.a
new A.lv6(x,d).$0()
x.W()
return null},
$S:8}
A.lv6.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lxh.prototype={
$1(d){var x,w,v,u,t,s=y.p,r=B.a([],s)
for(x=G.a_(d,0,y.l),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
t=B.a([],s)
if(u.a>0)t.push(O.b0)
t.push(u.b)
C.d.D(r,t)}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:60}
A.lw0.prototype={
$1(d){var x=this,w=x.a,v=x.b,u=x.d,t=x.e,s=y.p
if(d>=760)w=I.D(B.a([I.R(w.$1(B.a([v,x.c],s)),1),A6.kh,I.R(w.$1(B.a([u,t,x.f],s)),1)],s),C.v,null,C.b,C.j,0,null,null)
else{v=B.a([v,u,t],s)
u=x.r.c
u.toString
if(!(B.a2(u,C.aa,y.w).w.a.a<600))v.push(x.f)
v.push(x.c)
w=w.$1(v)}return w},
$S:90}
A.jGM.prototype={
$1(d){var x
if(d==null)return
x=this.a
x.n(new A.jGD(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jGD.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iNF.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc3(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qN(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nGq($.dp(),p.v(0,"start"),m,u,o,l,q.gpE(),n)
l=r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
o=q.c
m=C.q.ct(o,60)
o=C.q.a5(o,60)
o=E.nfh(p.v(0,"end"),l,new A.iNy(t),new P.ew(m,o,0))
m=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
l=B.a([],y.v)
for(x=y.L,w=0;w<3;++w){v=H.bh[w]
l.push(new E.AU(v.a,D.aW(v.b,s),x))}s=E.h2P(l,m,new A.iNz(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
m=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,U.jd,o,U.jd,s,U.jd,E.OX(C.ap,!1,u,!0,p.v(0,"note"),u,u,m,u,q,u,5,2,!1,new A.iNA(t),u,u,u)],y.p),C.k,u,C.b,C.f,0,C.c)},
$S:88}
A.iNy.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gc3()
new A.iN3(x,d).$0()
w.W()}},
$S:z+4}
A.iN3.prototype={
$0(){var x=this.b
return this.a.gc3().c=x.a*60+x.b},
$S:0}
A.iNz.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iN2(x,d).$0()
w.W()
return null},
$S:1}
A.iN2.prototype={
$0(){return this.a.gc3().d=this.b},
$S:0}
A.iNA.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iN1(x,d).$0()
w.W()
return null},
$S:1}
A.iN1.prototype={
$0(){return this.a.gc3().e=this.b},
$S:0}
A.lOw.prototype={
$1(d){var x=this.a
return x.jR(new A.lNS(x,d))},
$S:90}
A.lNS.prototype={
$0(){return A.oEu(this.a,this.b)},
$S:43}
A.lJI.prototype={
$1(d){return d.y},
$S:z+1}
A.lJJ.prototype={
$0(){return this.a.bw(H.d7)},
$S:0}
A.lJK.prototype={
$0(){return this.a.bw(H.fb)},
$S:0}
A.lJL.prototype={
$0(){return this.a.du(this.b)},
$S:0}
A.lJM.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(E.zL(k,k,!1,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k))
for(x=G.a_(j.a.c.z.a[0],0,y.n),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=this.b,t=e.b,s=y.O;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.Y())
q=r.b
p=q.a
switch(p[1].a){case 0:o=K.ZE
break
case 1:o=F.aXN
break
case 2:o=F.aXO
break
case 3:o=K.HF
break
default:o=k}n=j.a.c
n=new D.e(n.b.b).l5(q,n.cZ(p[3]))
m=j.a.c.b.b
l=D.aW(p[4],m)
p=p[0]
t.toString
p=new D.e(m).oW(p,t)
h.push(new E.OW(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(l+u+B.jG(p," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new A.Fr(24,new A.ecP(o,k),new G.ay("today-feed-lead-"+r.a,s)),k,k,!1,k))}return new A.DS(i,h,AN.pM)},
$S:z+28}
A.lJP.prototype={
$3$level(d,e,f){var x=f?A1.fE:A1.m7,w=this.a
w=B.bT([0,new Ad.wF(w),1,Aq.T9,2,new Ad.wF(w)],y.S,y.m)
return Ac.lT(null,B.a([new Ac.fu(null,null,B.a([d,C.an,e],y.p))],y.T),w,A1.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:175}
A.lHn.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lI8.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n,m=this.a,l=m.c
l.toString
x=new D.e(m.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
w=B.a([],y.e)
for(v=this.b,u=v.length,t=y.s,s=this.c,r=0;r<v.length;v.length===u||(0,B.H)(v),++r){q=v[r]
p=m.a.c
o=p.b.b
n=D.aW(q.b,o)
o=s?new D.e(o).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(o).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
w.push(new E.GX(n,new A.lIK(m,q),null,o,B.a([p.c7(q.d)],t),null))}return E.csu(l,w,x)},
$S:0}
A.lIK.prototype={
$0(){var x=this.a.a.c,w=x.a
w.o3(this.b.a)
x.z=w.giU()
x.W()
return null},
$S:0}
A.lHb.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dX(s.a)
x=new D.e(t).of(s)
u=new D.e(u.a.c.b.b).oO(x)
t=w.e
t=w.d?t.e:t.f
return B.J(v,v,v,new B.a7(C.F,v,v,B.jx(B.d(x,N.ji,v,1,v,v,v,v,v,v,w.c.a.cE(t,Am.a6),v,v,v,v,v),C.U),v),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)},
$S:95}
A.lHo.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lHp.prototype={
$2(d,e){var x,w,v,u,t=this,s=null
if(t.a){x=t.b.a.c
w=x.b.b
x=E.C9(!1,B.d(new D.e(w).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eop,!1,Ab.hI,x.gou())
v=t.c.length===0?s:t.d
u=Aa.tr(x,s,s,6,E.kn(B.d(new D.e(w).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eow,!1,Ab.i1,v,!1),8)}else{x=t.c.length===0?s:t.d
u=E.C9(!1,B.d(new D.e(t.b.a.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eol,!1,s,x)}x=e.d<1/0?C.a9:C.R
return new B.u(t.e,s,B.h(B.a([new I.at(1,x,t.f,s),T.ar,u],y.p),C.k,s,C.b,C.f,0,C.c),s)},
$S:31}
A.lKF.prototype={
$0(){return this.a.bw(H.d7)},
$S:0}
A.lKG.prototype={
$0(){return this.a.bw(H.fb)},
$S:0}
A.lKE.prototype={
$2(d,e){var x,w,v=this,u=null,t=v.a,s=y.p,r=B.a([],s),q=v.b,p=q.c
p.toString
p=B.S(p,C.z)
p=p==null?u:p.gR()
if((p==null?C.x:p).a_(15)/15>=1.2){p=q.c
p.toString
p=B.S(p,C.z)
p=p==null?u:p.gR()
p=t/((p==null?C.x:p).a_(15)/15)<300}else p=!1
x=v.c
w=v.d
if(p)r.push(B.h(B.a([x,T.ar,w],s),C.k,u,C.b,C.j,0,C.c))
else{p=v.e
r.push(new Au.eb(I.D(B.a([new B.u(p,u,x,u),A5.aE,new B.u(p,u,w,u)],s),C.k,u,C.b,C.j,0,u,u),u))}r.push(T.ar)
if(e.d<1/0)r.push(I.R(v.f,1))
else{s=q.c
s.toString
s=B.S(s,C.z)
s=s==null?u:s.gR()
r.push(new B.u(u,140*Math.min((s==null?C.x:s).a_(15)/15,1.5),v.f,u))}return new B.u(t,u,B.h(r,C.k,u,C.b,C.j,0,C.c),u)},
$S:31}
A.lGh.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.lGg.prototype={
$1(d){},
$S:23}
A.lVG.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.lVH.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=this,a1=null,a2=B.a([],y.s)
for(x=a0.a,w=x.c,v=a0.b,u=w.a===H.ao,t=0;t<7;++t){s=B.U(B.an(v),B.aw(v),B.aG(v)+t,0,0,0,0)
a2.push(u?H.ce[B.b5(s)-1]:w.gcs()[B.b5(s)-1])}s=a0.c
r=C.d.ci(a2,new A.lVA(a3,s,a4.b/7))
a2=y.p
q=B.a([],a2)
for(x=G.a_(x.d,0,y.S),p=J.P(x.a),x=x.b,o=new G.a0(p,x),n=a0.e,m=n.f,l=y.O,k=a0.d,n=n.e;o.B();){j=o.c
j=j>=0?new B.v(x+j,p.gF()):B.M(B.Y())
t=j.a
i=j.b
j=B.U(B.an(v),B.aw(v),B.aG(v)+t,0,0,0,0)
j=w.gcs()[B.b5(j)-1]
h=w.aY(i)
g=B.U(B.an(v),B.aw(v),B.aG(v)+t,0,0,0,0)
f=$.dp()
g=g.a===f.a&&g.b===f.b&&g.c===f.c
if(r){e=B.U(B.an(v),B.aw(v),B.aG(v)+t,0,0,0,0)
e=(u?H.ce[B.b5(e)-1]:w.gcs()[B.b5(e)-1])[0]}else{e=B.U(B.an(v),B.aw(v),B.aG(v)+t,0,0,0,0)
e=u?H.ce[B.b5(e)-1]:w.gcs()[B.b5(e)-1]}d=B.U(B.an(v),B.aw(v),B.aG(v)+t,0,0,0,0)
g=B.h(B.a([new I.br(1,C.a9,new A.drJ(t,i/k,g,a1),a1),Z.ed,new B.N(e,a1,s.u(d.a===f.a&&d.b===f.b&&d.c===f.c?n:m),a1,C.a1,a1,a1,a1,a1,a1,1,a1,a1,a1,a1,a1,new G.ay("today-day-label-"+t,l))],a2),C.k,a1,C.b,C.j,0,C.c)
q.push(new I.br(1,C.a9,new B.dj(new B.fZ(a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,j+", "+h,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,C.o,a1,a1,a1,a1),!1,!1,a1,!0,!1,g,a1),a1))}return I.D(q,C.h,a1,C.b,C.j,0,a1,a1)},
$S:z+29}
A.lVA.prototype={
$1(d){return A4.Ao(this.a,d,this.b)>this.c-2},
$S:20}
A.ixQ.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=C.i.G(e.b*0.45,6,18),q=e.d-1,p=this.a,o=q*C.i.G(p.d,0,1),n=o<2,m=B.a([],y.p)
for(x=this.b,w=x.w,v=0;v<4;++v)m.push(new B.lQ(0,q*v/4,0,s,s,s,new B.aA(w,!0,Af.m5,s),s))
q=x.r
m.push(B.dJ(0,new B.aA(q,!0,Af.m5,s),s,s,0,0,s,s))
w=n?3:1
if(!n)q=p.e?x.x:x.f
x=n?2:Math.min(r/2,4)
u=n?2:0
x=At.BB(new B.aj(u,u),new B.aj(x,x))
u=n?4:r
t=n?4:o
m.push(new B.a7(Ao.be,s,s,new B.n(new B.K(0,0,0,w),new B.ad(new B.ai(q,s,s,x,s,s,s,C.V),C.S,new B.u(u,t,s,s),new G.ay("today-day-slot-"+p.c,y.O)),s),s))
return new B.ac(C.N,s,C.a0,C.m,m,s)},
$S:156}
A.m0C.prototype={
$1(d){return new E.a6s(d,null)},
$S:z+30}
A.m0k.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.OV(B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.a([E.aAL(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.m05(d),!1),E.kn(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.m06(d),!1),E.C9(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.m_j(d))],y.p),x)},
$S:z+2}
A.m05.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.m06.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.m_j.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.m1i.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.m1u.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.a,r=s.c
r.toString
x=y.w
r=B.a2(r,C.aa,x).w.a.a<600?16:24
w=Math.floor(Math.max(0,Math.min(e.b-2*r,this.b)))
r=s.c
r.toString
r=B.a2(r,C.aa,x).w.a.a<600?16:24
v=s.c
v.toString
if(B.a2(v,C.aa,x).w.a.a<600)v=8
else{v=s.c
v.toString
v=B.a2(v,C.aa,x).w.a.a<600?16:24}u=s.c
u.toString
if(B.a2(u,C.aa,x).w.a.a<600)s=16
else{s=s.c
s.toString
s=B.a2(s,C.aa,x).w.a.a<600?16:24}x=B.a2(d,C.bc,x).w
return I.a3(new B.a7(C.N,t,t,new B.u(w,t,this.c.$1(w),t),t),C.m,t,C.u,t,t,new B.af(r,v,0,s+x.r.d),t,t,t,!1,C.y)},
$S:z+5}
A.lYu.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.c
t.toString
x=y.w
t=B.a2(t,C.aa,x).w.a.a<600?16:24
w=Math.floor(Math.max(0,Math.min(e.b-2*t,this.b)))
u=u.c
u.toString
return new B.n(new B.af(B.a2(u,C.aa,x).w.a.a<600?16:24,0,0,0),new B.a7(C.F,v,v,new B.u(w,v,new B.a7(C.aK,v,v,this.c,v),v),v),v)},
$S:154}
A.lZW.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Settings",g="Add entry",f="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",e="\u8a18\u9332\u3092\u8ffd\u52a0",d="Eintrag hinzuf\xfcgen",a0="Fieldwork Studio",a1=this.a,a2=a1.a.c
if(!a2.f){a2=a2.b.b
x=B.d(new D.e(a2).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return G.er(!0,B.Q(I.a3(E.aAZ(B.a([E.C9(!1,B.d(new D.e(a2).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,new A.lYH(a1))],y.p),F.eos,i,x,K.adZ),C.m,i,C.u,i,i,new B.K(24,24,24,24),i,i,i,!1,C.y),i,i),!0,!1,C.H,!0,!0)}w=a2.cZ("maya")
a2=y.w
x=B.a2(a3,C.aa,a2).w.a.a
if(x<600)x=L.bl
else x=x<1024?L.cy:L.bM
v=x===L.bl
x=B.a([],y.E)
for(u=G.a_(B.a([new B.v(a1.w,L.aG),new B.v(a1.x,L.bq),new B.v(a1.y,L.bq),new B.v(a1.z,L.aG)],y.U),0,y.b),t=J.P(u.a),u=u.b,s=new G.a0(t,u);s.B();){r=s.c
r=r>=0?new B.v(u+r,t.gF()):B.M(B.Y())
q=r.a
p=r.b
r=a1.a.c.b.b
x.push(new E.a6t(p.a,new B.N(new D.e(r).gkh()[q].a,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.N(new D.e(r).gkh()[q].b,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),p.b))}u=a1.a.c
t=u.CW
s=B.a([],y.u)
for(o=0;o<4;++o){n=H.bJ[o]
r=n.a
m=F.aIC[r]
A:{if(H.fb===n&&v){r=new D.e(a1.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Stunden")
break A}if(H.o4===n&&v){r=new D.e(a1.a.c.b.b).j(h,"\u0627\u0644\u0636\u0628\u0637","\u8a2d\u5b9a","Optionen")
break A}l=new D.e(a1.a.c.b.b)
r=[l.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),l.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),l.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),l.j(h,"\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][r]
break A}s.push(new E.aAO(new E.j4(m,i,i,i,i),r))}r=a1.a.c
m=r.r
r=r.as
a2=B.a2(a3,C.aa,a2).w.a.a
if(a2<600)a2=L.bl
else a2=a2<1024?L.cy:L.bM
l=a1.a
if(a2===L.bM){a2=A.ltx(a1)
a2=E.C9(!1,B.d(new D.e(l.c.b.b).j(g,f,e,d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),K.xz,!1,i,a2)}else{a2=l.c.b.b
l=new D.e(a2).j(g,f,e,d)
a2=new D.e(a2).j(g,f,e,d)
l=E.cX0(E.LD(!1,K.xz,A.ltx(a1),i,a2,!1),l)
a2=l}l=A.m7P(w)
k=B.d(w,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
j=a1.a.c
k=E.zL(new E.OU(l,40,i,i),new A.lYI(a1),!1,B.d(new D.e(j.b.b).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),k,i)
switch(j.r.a){case 0:l=A.oFa(a1)
break
case 1:l=A.oBj(a1)
break
case 2:l=A.oCd(a1)
break
case 3:l=A.oC_(a1)
break
default:l=i}return E.nGI(new E.b9L(s,m.a,new A.lYJ(a1),l,i,Aj.DQ,a2,k,r==null,i),u.gpH(),t,x)},
$S:135}
A.lYH.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fc(H.bj)
return null},
$S:0}
A.lYJ.prototype={
$1(d){return this.a.bw(H.bJ[d])},
$S:2}
A.lYI.prototype={
$0(){return this.a.bw(H.o4)},
$S:0}
A.m86.prototype={
$1(d){return d.length!==0},
$S:20}
A.m7V.prototype={
$1(d){return(d.length===0?C.dh:new B.hE(d)).gai(0).toUpperCase()},
$S:11}
A.jNz.prototype={
$1(d){return d.a===this.a.c},
$S:94}
A.kPy.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.gfw(),s=t.b,r=B.a2(d,v,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?v:q.gR()
if(q==null)q=C.x}else q=new B.c0(q)
q=r.oJ(!0,q)
r=E.noF(s.r,s.f,C.af)
x=E.noF(s.r,s.f,C.I)
w=v
switch(s.a.a){case 0:break
case 1:w=C.af
break
case 2:w=C.I
break}return B.hx(E.nGl(w,new A.kPx(u,s),x,!1,new A.cmJ(t,u.e),new B.lN(s.b.b,v,v),v,N.ia,r,"Stint"),q)},
$S:299}
A.kPx.prototype={
$2(d,e){var x,w,v,u=this.a,t=B.az(y.Y,y.o)
for(x=[!1,!0],w=0;w<2;++w){v=x[w]
t.a2(0,new B.cH(C.cT,!v,!1,!1,v,C.aO),new A.kPv(u))}e.toString
return new S.hn(this.b,AR.Dq(new Az.hw(t,e,null),new A.kPw(u)),null)},
$S:z+31}
A.kPw.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.i8()},
$S:0}
A.kPv.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.hl()},
$S:0};(function installTearOffs(){var x=a._instance_0u
x(A.c0i.prototype,"giv","cf",3)
var w
x(w=A.brI.prototype,"gip","ed",3)
x(w,"gic","hl",6)
x(w,"gkT","i8",6)})();(function inheritance(){var x=a.inheritMany
x(B.k,[A.c01,A.aVp,A.aU4,A.bRJ,A.cmJ])
x(B.m,[A.c0i,A.c9m,A.c0z,A.brI,A.eel])
x(B.dV,[A.iFo,A.iFp,A.iKS,A.iKd,A.iJ6,A.iJ9,A.llV,A.lly,A.llv,A.lkj,A.lj_,A.lhv,A.lhj,A.ldF,A.m4G,A.ls4,A.lvZ,A.iNF,A.lJM,A.lHo,A.lHp,A.lKE,A.lVG,A.lVH,A.ixQ,A.m1u,A.lYu,A.lZW,A.kPy,A.kPx])
x(B.d8,[A.iFY,A.iFZ,A.iIX,A.iIY,A.iGw,A.iG3,A.iIZ,A.iJ7,A.iJ_,A.iJ1,A.iJ4,A.iJ5,A.iJ8,A.iGv,A.kgS,A.kgI,A.kgJ,A.lmK,A.lmJ,A.lm9,A.lkA,A.lkz,A.lkx,A.lky,A.lh8,A.liT,A.lhA,A.liW,A.lhz,A.liX,A.lhy,A.liY,A.lhx,A.lke,A.liZ,A.lap,A.lb6,A.lb7,A.lgz,A.le_,A.ldb,A.ldc,A.lcI,A.lbZ,A.lcJ,A.lcK,A.lbX,A.lcL,A.ldZ,A.lcM,A.mcP,A.mcQ,A.mch,A.lyq,A.lyg,A.lrV,A.lrO,A.lrN,A.lyK,A.ltp,A.lto,A.lxZ,A.lrc,A.lqZ,A.lrb,A.lvU,A.lvV,A.lvW,A.lvX,A.lvY,A.lw_,A.lxh,A.lw0,A.jGM,A.iNy,A.iNz,A.iNA,A.lOw,A.lJI,A.lJP,A.lHn,A.lHb,A.lGg,A.lVA,A.m0C,A.m0k,A.lYJ,A.m86,A.m7V,A.jNz])
x(B.dR,[A.iJ0,A.iJ3,A.lfG,A.liV,A.lhw,A.laq,A.lar,A.l9J,A.las,A.lb8,A.laQ,A.lb9,A.lba,A.lgU,A.lgI,A.lga,A.lgA,A.lfn,A.lc0,A.lc_,A.lbY,A.lcE,A.ldG,A.ldH,A.mci,A.lyh,A.ls3,A.ls5,A.ltF,A.lsW,A.ltT,A.lxQ,A.lxR,A.lrl,A.lr_,A.lu7,A.lu6,A.lv7,A.lv6,A.jGD,A.iN3,A.iN2,A.iN1,A.lNS,A.lJJ,A.lJK,A.lJL,A.lI8,A.lIK,A.lKF,A.lKG,A.lGh,A.m05,A.m06,A.m_j,A.m1i,A.lYH,A.lYI,A.kPw,A.kPv])
x(B.i,[A.dzX,A.c1u,A.e4T,A.bhx,A.cb3,A.epc,A.drJ,A.ecP,A.aWh,A.DS,A.Fr,A.bmo])})()
B.cz(b.typeUniverse,JSON.parse('{"c01":{"k":[],"b":[]},"bhx":{"i":[],"b":[]},"aVp":{"k":[],"b":[]},"aU4":{"k":[],"b":[]},"c0z":{"m":["aU4"]},"brI":{"m":["cmJ"]},"DS":{"i":[],"b":[]},"bRJ":{"k":[],"b":[]},"cmJ":{"k":[],"b":[]},"c0i":{"m":["c01"]},"dzX":{"i":[],"b":[]},"c1u":{"i":[],"b":[]},"e4T":{"i":[],"b":[]},"c9m":{"m":["aVp<1>"]},"cb3":{"i":[],"b":[]},"epc":{"i":[],"b":[]},"drJ":{"i":[],"b":[]},"ecP":{"i":[],"b":[]},"aWh":{"i":[],"b":[]},"Fr":{"i":[],"b":[]},"bmo":{"i":[],"b":[]},"eel":{"m":["bRJ"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eT"),k:x("aX"),e:x("o<GX>"),u:x("o<aAO>"),x:x("o<Tm>"),v:x("o<AU<l>>"),M:x("o<AU<ek>>"),D:x("o<AU<el>>"),Z:x("o<a6p>"),g:x("o<a_o>"),q:x("o<wS<en>>"),E:x("o<a6t>"),B:x("o<cG>"),c:x("o<dd>"),C:x("o<ej>"),U:x("o<+(dO<m<k>>,jv)>"),K:x("o<+glyph,label,run(kb,l,~())>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),r:x("al<fk>"),z:x("al<m<k>>"),F:x("al<c0z>"),t:x("al<brI>"),a:x("W<l>"),w:x("eU"),W:x("a_n<en>"),L:x("AU<l>"),P:x("AU<ek>"),Q:x("AU<el>"),V:x("Ca"),R:x("wS<en>"),b:x("+(dO<m<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),Y:x("h_"),X:x("ef"),N:x("l"),m:x("pj"),d:x("ek"),A:x("el"),j:x("lD<l>"),O:x("ay<l>"),G:x("aV<l>"),l:x("b"),y:x("A"),i:x("r"),S:x("x"),f:x("a8?"),H:x("~"),o:x("~()")}})();(function constants(){var x=a.makeConstList
F.cls=new B.af(0,0,0,8)
F.adV=new E.kb("M3 6h.5M8 6h13M3 12h.5M8 12h13M3 18h.5M8 18h13",!1)
F.enX=new E.kb("M3 7h3m5 0h10M3 17h10m5 0h3M11 7a2.5 2.5 0 1 1-5 0 2.5 2.5 0 1 1 5 0M18 17a2.5 2.5 0 1 1-5 0 2.5 2.5 0 1 1 5 0",!1)
F.aIC=x([K.aXS,F.adV,K.HF,F.enX],B.L("o<kb>"))
F.aXN=new E.kb("M7 4v16l13-8Z",!1)
F.enY=new E.kb("M10 2h4M12 14V9M20 14a8 8 0 1 1-16 0 8 8 0 1 1 16 0",!1)
F.aXO=new E.kb("M4 5h16v11H9l-5 4Z",!1)
F.eo7=new E.kb("M3 6a1 1 0 0 1 1-1h5l2 2h9a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1Z",!1)
F.aXT=new E.kb("M10 4H5a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h5M15 8l4 4-4 4M19 12H9",!0)
F.eob=new E.kb("M15 6v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 1 0-3-3",!1)
F.eoc=new E.kb("M3 6h18M9 6V3h6v3M6 6l1 15h10l1-15M10 10v7m4-7v7",!1)
F.eof=new E.kb("M20 12a8 8 0 1 1-2.34-5.66M20 3v4h-4",!1)
F.enZ=new E.kb("M6 3h8l5 5v13H6ZM14 3v5h5",!1)
F.eoi=new E.j4(F.enZ,null,null,null,null)
F.eoa=new E.kb("M5 3h11l3 3v14a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1ZM8 3v5h7V3M8 21v-7h8v7",!1)
F.aXZ=new E.j4(F.eoa,null,null,null,null)
F.eol=new E.j4(F.aXN,null,null,null,null)
F.eom=new E.j4(K.aXP,null,null,null,null)
F.aY_=new E.j4(K.HF,null,null,null,null)
F.eon=new E.j4(K.MC,null,null,null,null)
F.eo8=new E.kb("M3 5h18M6 12h12m-9 7h6",!1)
F.eoo=new E.j4(F.eo8,null,null,null,null)
F.eo5=new E.kb("M6 6h12v12H6Z",!1)
F.eop=new E.j4(F.eo5,null,null,null,null)
F.aY0=new E.j4(K.ZG,null,null,null,null)
F.eoq=new E.j4(F.aXO,null,null,null,null)
F.eos=new E.j4(F.aXT,null,null,null,null)
F.eoe=new E.kb("M3 3l18 18M17.5 18H7a4 4 0 0 1-.6-8A6 6 0 0 1 9 6.3M13 6a6 6 0 0 1 4.6 4.4A4 4 0 0 1 20.8 16",!1)
F.eot=new E.j4(F.eoe,null,null,null,null)
F.eo2=new E.kb("M4 11V9a3 3 0 0 1 3-3h13m-3-3 3 3-3 3M20 13v2a3 3 0 0 1-3 3H4m3-3-3 3 3 3",!1)
F.eow=new E.j4(F.eo2,null,null,null,null)
F.eoP=new E.aAW(null,26,null)
F.fq9=new A.Fr(24,F.aY_,null)
F.eor=new E.j4(F.adV,null,null,null,null)
F.fqf=new A.Fr(40,F.eor,AC.oT)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"piV","ocW",()=>{var w,v=B.a([],B.L("o<dX>"))
for(w=0;w<6;++w)v.push(K.abn[w].gNM())
return v})
x($,"pfT","obv",()=>{var w,v,u,t,s=B.a([],B.L("o<oL>"))
for(w=$.ocW(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(S.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["nMtfayiU6K2PFFxRpsl2KLAJVyo="]=a.current})($__dart_deferred_initializers__);