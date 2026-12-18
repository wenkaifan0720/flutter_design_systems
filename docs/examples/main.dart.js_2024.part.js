((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ap,Aq,A2,Ar,As,At,G,Au,S,A3,Av,Aw,A4,Ax,Ay,A5,Y,Az,A6,T,AA,AB,AC,A7,AD,A8,A9,AE,AF,AG,D,O,A={
nPg(d){var x,w,v,u,t=Q.wf(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).aY(s)
w=new D.e(d.a.c.b.b).mK(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).aY(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.ngQ(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).aY(q)
v=new D.e(d.a.c.b.b).mK(q)
return B.a([w,A.ngQ(null,!0,new D.e(d.a.c.b.b).q0(p),x,t,v)],y.d)},
oxM(d){var x,w,v,u=d.a.c.glk().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pk(x.gpB(),u)
x=A.ngQ(null,!0,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
nOA(d,e,f){var x=null
return E.bfU(B.h(B.a([B.J(x,x,x,new E.Jt(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),f],y.p),C.k,x,C.b,C.j,12,C.c),V.b3)},
nOY(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wd(d.a.c),t=d.a.c,s=t.b.b,r=new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),q=new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v)
s=new D.e(s).glb()
return A.nOA(d,r,E.nK1(u.b,60,0,u.a,q,Q.we(t),s,u.c))},
nOC(d,e){var x,w,v,u,t=null,s="Estimate and actual time",r="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",q="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",p="Gesch\xe4tzte und tats\xe4chliche Zeit",o=d.a.c.b.b,n=new D.e(o).j(s,r,q,p)
o=new D.e(o).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.bB(x)
if(x==null)x=$.bA()
w=d.c
w.toString
w=E.bB(w)
if(w==null)w=$.bA()
w=B.d(o,t,t,t,t,t,t,t,t,t,x.c.d.u(w.a.x),t,t,t,t,t)
x=d.a.c
o=new D.e(x.b.b).j(s,r,q,p)
x=Q.wb(x)
v=d.a.c
u=new D.e(v.b.b).glb()
v=Q.wc(v)
return A.nOA(d,n,B.h(B.a([w,E.nK8(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.kgq(d),e,o,v,x,u)],y.p),C.k,t,C.b,C.j,12,C.c))},
oza(d){var x=null
return B_.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.l4i(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.l4j(d),y.H)},
oz1(d){return new A.l3l(d)},
nQ9(d){var x
d.e.fJ(V.dr)
x=d.a.c
new A.l3o().$1(x.c)
x.W()},
oz7(d){var x=null,w=d.a.c.gjo(),v=T.fI(d.a.c.d,y.N),u=d.a.c.c.gng()&&J.hf(d.a.c.z.a[3]),t=d.a.c,s=t.b.b,r=B.d(new D.e(s).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
r=E.d1T(B.a([E.xb(B4.v9,x,t.gdV(),x,x,new D.e(s).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giB()],y.p),!1,x,r)
return A.d2I(d.lw(new A.l3L(d,v,w,u)),x,!1,!0,r)},
oyT(d){var x,w,v,u,t=y.N,s=A.nQ8(d,T.fI(d.a.c.d,t)),r=T.fI(d.a.c.d,t).gag(0)===0
t=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
x=B.a([],y.p)
for(w=0;w<3;++w){v=s[w]
u=r?null:v.b
x.push(new E.B6(v.a,u,v.c,v.e,!1,K.Oc,null))}return E.nKl(x,new A.l2s(d,s,r),t)},
nQ8(d,e){var x,w,v,u=null,t=B.aS(e,y.N),s=t.a!==0&&J.n8(d.a.c.z.a[3],new A.l2u(t)).cK(0,new A.l2v()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
r.toString
w=w.b.b
return B.a([new E.Ju(x,new A.l2w(d,t,s),Y.pl,!1),new E.Ju(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.l2x(d,t,s),A3.Ca,!1),new E.Ju(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.l2y(d,t,s),AB.TN,!0)],y.A)},
oz4(d,e,f){return E.ngN(!0,new A.l3t(f),A.nQ8(d,e),f)},
bpX(d,e,f,g){var x=0,w=B.ar(y.H),v,u,t,s,r,q,p,o,n,m,l
var $async$bpX=B.as(function(h,i){if(h===1)return B.ao(i,w)
for(;;)switch(x){case 0:m=d.a.c.as
l=e.k(0,m==null?null:m.b.a)
if(l){x=3
break}else i=l
x=4
break
case 3:x=5
return B.ae(d.cI(),$async$bpX)
case 5:i=!i
case 4:if(i){x=1
break}m=d.c
if(m==null){x=1
break}case 6:switch(f.a){case 0:x=8
break
case 2:x=9
break
case 1:x=10
break
default:x=7
break}break
case 8:d.a.c.iO(e,!g)
x=7
break
case 9:u=d.a.c.oL(e)
m=d.gfh()
t=d.c
t.toString
m=$.aE.CW$.x.v(0,m.b)
if(m==null)m=t
t=d.a.c.b.b
E.n5_(m,new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.l3w(d,u))
x=7
break
case 10:t=d.a.c.b.b
s=new D.e(t).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
t=new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
r=B.a([],y.a)
for(q=y.a2,p=0;p<3;++p){o=H.bh[p]
r.push(new E.Ui(new B.N(D.aW(o.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),o.a,A3.Ca,q))}x=11
return B.ae(E.o5O(r,t,m,s,y.N),$async$bpX)
case 11:n=i
if(d.c!=null&&n!=null)d.a.c.oA(e,n)
x=7
break
case 7:case 1:return B.ap(v,w)}})
return B.aq($async$bpX,w)},
l2A(d){return A.oyW(d)},
oyW(d){var x=0,w=B.ar(y.H),v,u,t
var $async$l2A=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v={}
u=d.a.c
t=u.c
v.a=t.a
v.b=t.b
v.c=t.d
v.d=t.e
x=2
return B.ae(d.bg7(new A.l3e(v,d),new A.l3f(v,d),new D.e(u.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$l2A)
case 2:return B.ap(null,w)}})
return B.aq($async$l2A,w)},
oyZ(d){return new A.l3i(d)},
oH4(d){return new G.a5(new A.m4t(d),null)},
oCE(d){var x,w=null,v=d.a.c,u=new D.e(v.b.b).qj(v.Q)
v=d.a.c
x=new D.e(v.b.b).p6(v.Q,!0)
v=d.a.c.b.b
return F.D(B.a([A.nKo(A4.G1,new A.lzu(d),48,new D.e(v).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),F.R(B.J(w,w,w,new B.a6(!0,new G.a5(new A.lzv(d,u,x),w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),1),A.nKo(Ax.TM,new A.lzw(d),48,new D.e(v).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,w,C.b,C.j,6,w,w)},
oCD(d){var x=d.a.c,w=x.w
return d.aIw(new D.e(x.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),d.lw(new A.lzt(w,d)))},
oCA(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.Q,j=l.hp(k),i=J.kz(7,y.k)
for(x=0;x<7;++x)i[x]=B.U(B.an(k),B.aw(k),B.aG(k)+x,0,0,0,0)
w=d.a.c.jc(k)
l=d.a.c
v=l.b.e
u=B0.vd(l)
l=d.c
l.toString
l=B.S(l,C.z)
l=l==null?m:l.gR()
t=(l==null?C.x:l).a_(1)
l=d.c
l.toString
l=E.bB(l)
s=(l==null?$.bA():l).a
l=d.c
l.toString
l=E.bB(l)
r=(l==null?$.bA():l).c
l=d.a.c.b.b
q=new D.e(l).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
p=new D.e(l).gn7()
o=E.nK0(m,q,m,u.b,m,new D.e(l).pu(w,v),160*C.i.G(t,1,1.6),u.a,p)
p=r.x
l=s.x
q=y.p
n=B.h(B.a([B.d(new D.e(d.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).aY(v),m,m,m,m,m,m,m,m,m,r.c.u(s.w),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).oZ(w,v),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m)],q),C.v,m,C.b,C.j,4,C.c)
l=B.a([],q)
if(t>1.4)C.d.D(l,B.a([B.Q(o,m,m),n],q))
else l.push(F.D(B.a([o,F.R(n,1)],q),C.h,m,C.b,C.j,18,m,m))
l.push(new G.a5(new A.lz6(d,i,j),m))
l.push(E.Ua(B.d(new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,A7.el,m,A.nRy(d)))
return B.h(l,C.k,m,C.b,C.j,10,C.c)},
oCz(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1=a4.a.c,a2=a1.Q,a3=a1.mp(a2)
a1=a4.c
a1.toString
a1=B.S(a1,C.z)
a1=a1==null?a0:a1.gR()
x=(a1==null?C.x:a1).a_(1)>=1.6
if(a3.length===0)return E.bT9(a0,A2.rb,a0,a0,B.d(new D.e(a4.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0))
a1=a4.a.c.pv(a2,a5)
w=y.p
v=B.a([],w)
for(u=a4.a.c.nl(a2),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a4.a.c.b.b).nk(r)
p=a4.a.c
o=p.b.b
n=o===H.ao?"\u060c ":" \xb7 "
p=new D.e(o).aY(p.hp(a2)[B.b5(r)-1])
o=B.a([],w)
for(m=C.d.gaN(a3),l=new B.mb(m,new A.lz4(r));l.B();){k=m.gF()
j=a4.a.c.b.b
i=k.a
h=D.aW(i[3],j)
j=new D.e(j).fN(i[5])
g=new D.e(a4.a.c.b.b).fN(i[1])
f=a4.a.c
e=f.b.b===H.ao?"\u060c ":" \xb7 "
f=f.c7(i[4])
d=x?"\n"+new D.e(a4.a.c.b.b).aY(i[1]-i[5]):""
i=x?a0:new B.N(new D.e(a4.a.c.b.b).aY(i[1]-i[5]),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
o.push(new E.M1(new B.N(h,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),new B.N(j+"\u2013"+g+e+f+d,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),a0,i,a0,!1,!1,a0,a0,!1,a0,K.a1Q,a0))}v.push(new E.a7R(r,new B.N(q+n+p,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),B.h(o,C.k,a0,C.b,C.j,0,C.c),!1,a0,a0))}return E.nJP(v,a1,B9.dF,!0,new A.lz5(a4,a2),y.k)},
lz7(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lz7=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=new B.al(null,y.cd)
x=2
return B.ae(d.bg7(new A.lz9(d,v),new A.lza(d,v),new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lz7)
case 2:u=f
t=d.c
if(t!=null&&u===!0)E.n5_(t,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.ap(null,w)}})
return B.aq($async$lz7,w)},
nRy(d){return new A.lzb(d)},
oCB(d){return new A.lzc(d)},
lzn(d){var x=0,w=B.ar(y.H),v,u
var $async$lzn=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.ae(E.csw(new A.lzq(d),u,!0,y.y),$async$lzn)
case 2:v=f
if(d.c!=null&&v===!0){u=d.a.c
u.f=!1
u.fc(H.bj)}return B.ap(null,w)}})
return B.aq($async$lzn,w)},
oCC(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="System",f="Standard",e="Fieldwork Studio",d="Weekly target",a0="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a1="Wochenziel",a2=a5.a.c.b,a3=a2.b,a4=new D.e(a3).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a3=new D.e(a3).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a2.a
w=B.a([],y.J)
for(v=y.D,u=0;u<3;++u){t=L.ix[u]
s=new D.e(a5.a.c.b.b)
w.push(new E.pT(t,[s.j(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),s.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][t.a],v))}a3=E.aMW(w,a3,new A.lzh(a2),x,y.h)
x=a5.a.c.b.b
w=new D.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
v=a2.d
if(v==null)v=0
s=y.db
x=B.a([new E.pT(0,new D.e(x).j(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s)],y.Y)
for(r=[1,1.5,2],u=0;u<3;++u){q=r[u]
p=new D.e(a5.a.c.b.b)
o=p.dL(C.i.a3(q*100))
n=o+"%"
x.push(new E.pT(q,p.j(n,o+"\u066a",n,o+"\xa0%"),s))}x=E.aMW(x,w,new A.lzi(a2),v,y.i)
w=new D.e(a5.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
v=a2.b
s=B.a([],y.V)
for(r=y.K,u=0;u<4;++u){m=H.i9[u]
s.push(new E.pT(m,m.c,r))}w=E.aMW(s,w,new A.lzj(a2),v,y.X)
v=new D.e(a5.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
s=a5.c
s.toString
s=E.bB(s)
if(s==null)s=$.bA()
r=a5.a.c.b.b
p=y.Z
n=y.p
l=B.h(B.a([new A.a0G(a4,h),a3,x,w,E.aMW(B.a([new E.pT(X.xC,new D.e(r).j(f,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",f),p),new E.pT(A0.o7,new D.e(r).j("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),p),new E.pT(X.i_,new D.e(r).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),p)],y.Q),v,a5.a.d,s.e,y.by)],n),C.k,h,C.b,C.j,12,C.c)
s=a5.a.c
v=new D.e(s.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
s=B.d(s.cZ("maya"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
p=a5.a.c
r=B.d(new D.e(p.b.b).j(e,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",e),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
s=E.DK(!1,h,E.nJR(h,p.cZ("maya"),36),h,h,h,h,r,s,h)
r=B.d(new D.e(a5.a.c.b.b).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
r=B.a([s,E.DK(!0,h,B1.G5,A.oCB(a5),h,!1,h,h,r,h)],n)
s=a5.a.c.b.b
p=new D.e(s).j(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
w=new D.e(s).j(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
x=a2.e
w=E.nK2(55,new A.lzk(a2),new A.lzl(a5),w,(x/60-5)/55)
x=E.hvG(new D.e(s).aY(x),0)
s=new D.e(a5.a.c.b.b).aY(300)
a3=new D.e(a5.a.c.b.b).aY(3600)
a4=a5.c
a4.toString
a4=E.bB(a4)
if(a4==null)a4=$.bA()
k=a5.c
k.toString
k=E.bB(k)
if(k==null)k=$.bA()
j=B.h(B.a([new A.a0G(p,h),E.bfU(F.D(B.a([w,F.R(new B.a6(!0,B.h(B.a([x,B.d(s+" \u2013 "+a3,h,h,h,h,h,h,h,h,h,a4.c.x.u(k.a.x),h,h,h,h,h)],n),C.v,h,C.b,C.j,6,C.c),h),1)],n),C.h,h,C.b,C.j,20,h,h),V.b3)],n),C.k,h,C.b,C.j,0,C.c)
k=a5.a.c.b.b
a4=new D.e(k).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
k=new D.e(k).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio.")
a3=a5.c
a3.toString
a3=E.bB(a3)
if(a3==null)a3=$.bA()
x=a5.c
x.toString
x=E.bB(x)
if(x==null)x=$.bA()
i=B.h(B.a([new A.a0G(a4,h),E.Js(B.d(k,h,h,h,h,h,h,h,h,h,a3.c.d.u(x.a.at),h,h,h,h,h),h,h,!1)],n),C.k,h,C.b,C.j,0,C.c)
return a5.aIw(new D.e(a5.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),new G.a5(new A.lzm(l,new A.JI(v,r,16,h),j,i),h))},
nS3(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.x:x).a_(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
oEU(d){return d.aIx(new D.e(d.a.c.b.b).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),d.lw(new A.lOk(d)),B.a([E.xb(Ak.C8,null,d.gip(),null,null,new D.e(d.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new G.cp(d.giB(),d.z)],y.p))},
oDF(d,e,f,g){var x=null,w=new A.lFG(d),v=new A.lFH()
return B.h(B.a([v.$2(new A.a0G(e.c,x),new A.a0G(f.c,x)),v.$3$level(B.iy(new G.cp(w.$1(e),d.x),x,x,x),w.$1(f),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oE3(d,e){var x,w,v=null,u=d.c
u.toString
x=E.bB(u)
if(x==null)x=$.bA()
u=d.c
u.toString
w=B.aB(u,!0)
if(E.bB(u)==null)$.bA()
u=d.c
u.toString
if(E.bB(u)==null)$.bA()
return w.dN(M.tX(v,v,x.a.gra(),v,v,new A.lGB(x,e),v,v,!0,v,1,!1,new M.ch(1,650),v,v,v,1400,y.N))},
oEx(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lK5(j),v),v.l("b7.E"))
w=d.c
w.toString
w=E.bB(w)
t=(w==null?$.bA():w).a
w=d.c
w.toString
w=E.bB(w)
s=(w==null?$.bA():w).c
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gR()
q=(w==null?C.x:w).a_(1)
w=new A.lK4(d,j,s,x,t)
v=C.i.G(q,1,1.5)
p=d.a
p=B.d(x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
if(x)o=t.ch.cO()>0.4?t.ja(K.ez):t.j9(K.ev)
else o=t.at
n=y.p
o=F.D(B.a([new E.u4(x,l,8*v,AQ.nz),new F.at(1,C.R,new E.Jt(p,o,1,AR.m9),l)],n),C.h,l,C.b,C.j,8,l,l)
v=d.a
if(k)k=w.$1(v.c.a.e.$0())
else{k=v.c.jv(C.eJ)
k=O.ll(new A.lK6(w),d.a.c.a.e.$0(),k,y.k)}w=i==null?l:i.a
v=t.gyP()
if(x)p=t.ch.cO()>0.4?t.ja(K.ez):t.j9(K.ev)
else p=t.at
m=d.c
m.toString
m=M.bS(m)!==N.ab?C.ac:C.fS
p=B.a([M.fn(new A.lK7(x,d,i,s),l,C.dt,m,new G.ay(w,y.cb),l,new B.k4(v,p),y.d1)],n)
if(x)p.push(B.d(d.a.c.c7(i.d)+A.nS3(d)+new D.e(d.a.c.b.b).os(j.a),l,l,l,l,l,l,l,l,l,s.f.u(t.gyP()),l,l,l,l,l))
else{if(r!=null){w=r.a
w=w[1]===H.ld&&w[3]==="maya"}else w=!1
if(w){w=d.a.c
p.push(B.d(new D.e(w.b.b).l5(r,w.cZ(r.a[3])),l,l,l,l,l,l,l,l,l,s.f.u(t.ax),l,l,l,l,l))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f.u(t.gyP()),l,l,l,l,l))}return new G.cp(E.bfU(new G.a5(new A.lK8(x,d,q,u,new A.lK9(x,d,q,u),E.Js(B.h(B.a([o,k,B.h(p,C.k,l,C.b,C.j,2,C.c)],n),C.k,l,C.cU,C.j,8,C.c),AO.lc,AD.Sp,x)),l),Z.aX),L.iN)},
oDx(d){var x,w,v,u=d.c
u.toString
u=E.bB(u)
if(u==null)u=$.bA()
x=d.c
x.toString
x=E.bB(x)
if(x==null)x=$.bA()
w=$.dp()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
return E.bfU(new G.a5(new A.lFE(d,d.a.c.jc(v),d.a.c.hp(v),new A.lFF(x.c,u.a,d)),null),Z.aX)},
oDK(d,e){var x,w,v,u,t=null,s=d.c
s.toString
s=E.bB(s)
if(s==null)s=$.bA()
x=d.a.c
w=x.z.a[4]
w=w==null?t:w.b
v=e.a
u=w===v
x=B.a([D.aW(e.b,x.b.b),x.c7(e.d)],y.s)
if(u)x.push(new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"))
return M.bC(t,!1,new A.lFX(e,s.a,d,u),e.y,t,!0,t,!0,t,t,!1,new G.ay("plan-"+v,y.O),!0,C.r,!1,t,t,t,new A.lFY(d,e),t,N.em,!1,t,C.d.aD(x,", "),t,t,t,t)},
nRS(d,e,f,g,h,i,j){var x,w,v,u,t,s=null,r=d.c
r.toString
r=E.bB(r)
x=(r==null?$.bA():r).a
r=d.c
r.toString
r=E.bB(r)
w=(r==null?$.bA():r).c
r=e?20:0
v=f?s:0
if(f)u=e?0:20
else u=s
t=y.p
return B.J(s,s,s,new B.ac(C.N,s,C.a0,C.m,B.a([new B.dm(23,r,s,v,2,u,new B.aA(x.ay,!0,s,s),s),new B.n(Aq.ni,F.D(B.a([new B.u(24,20,B.Q(new E.u4(!1,s,9,new G.ay(g,y.O)),s,s),s),F.R(B.h(B.a([B.d(i,s,s,s,s,s,s,s,s,s,w.x.d5(Ar.a6),s,s,s,s,s),B.d(j,s,s,s,s,s,s,s,s,s,w.e.u(x.at),s,s,s,s,s),B.d(h,s,s,s,s,s,s,s,s,s,w.f,s,s,s,s,s)],t),C.k,s,C.b,C.j,2,C.c),1)],t),C.v,s,C.b,C.j,12,s,s),s)],t),s),!0,s,s,s,s,s,!0,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,i+", "+j+", "+h,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)},
n__(d){var x=0,w=B.ar(y.l),v
var $async$n__=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae($.oc1(),$async$n__)
case 3:v=new A.bRN(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$n__,w)},
nlg(d){return AF.zH(new A.mde(d),C.ac,null,C.ac,y.H)},
cjs:function cjs(d,e,f){this.c=d
this.d=e
this.a=f},
cjx:function cjx(){var _=this
_.e=_.d=$
_.c=_.a=null},
l4o:function l4o(d){this.a=d},
l4p:function l4p(d){this.a=d},
l4u:function l4u(d){this.a=d},
l4v:function l4v(d){this.a=d},
l5e:function l5e(d,e){this.a=d
this.b=e},
l5b:function l5b(d,e,f){this.a=d
this.b=e
this.c=f},
l4D:function l4D(d){this.a=d},
l4A:function l4A(d){this.a=d},
l4B:function l4B(d,e){this.a=d
this.b=e},
l4C:function l4C(d,e){this.a=d
this.b=e},
l4N:function l4N(d,e){this.a=d
this.b=e},
l4Y:function l4Y(d,e){this.a=d
this.b=e},
l55:function l55(d,e){this.a=d
this.b=e},
l56:function l56(d,e){this.a=d
this.b=e},
l57:function l57(d,e){this.a=d
this.b=e},
l58:function l58(d,e){this.a=d
this.b=e},
l59:function l59(d,e){this.a=d
this.b=e},
l5a:function l5a(d){this.a=d},
bYq:function bYq(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ija:function ija(d,e){this.a=d
this.b=e},
ij9:function ij9(d,e){this.a=d
this.b=e},
ij8:function ij8(d,e,f){this.a=d
this.b=e
this.c=f},
ij5:function ij5(d,e){this.a=d
this.b=e},
ij4:function ij4(d,e){this.a=d
this.b=e},
ij6:function ij6(d){this.a=d},
ij7:function ij7(d,e){this.a=d
this.b=e},
dSu:function dSu(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
kgq:function kgq(d){this.a=d},
cjo:function cjo(d,e){this.a=d
this.b=e},
l4j:function l4j(d){this.a=d},
l4i:function l4i(d){this.a=d},
l4f:function l4f(d){this.a=d},
l4c:function l4c(d){this.a=d},
l49:function l49(d){this.a=d},
l42:function l42(d){this.a=d},
l41:function l41(d,e){this.a=d
this.b=e},
l3W:function l3W(){},
l3V:function l3V(d,e){this.a=d
this.b=e},
l3S:function l3S(d,e){this.a=d
this.b=e},
l3X:function l3X(d){this.a=d},
l3l:function l3l(d){this.a=d},
l3o:function l3o(){},
l3L:function l3L(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l3C:function l3C(d){this.a=d},
l3y:function l3y(d){this.a=d},
l3D:function l3D(d){this.a=d},
l3E:function l3E(d,e){this.a=d
this.b=e},
l3x:function l3x(d,e){this.a=d
this.b=e},
l2s:function l2s(d,e,f){this.a=d
this.b=e
this.c=f},
l2r:function l2r(d,e){this.a=d
this.b=e},
l2u:function l2u(d){this.a=d},
l2v:function l2v(){},
l2w:function l2w(d,e,f){this.a=d
this.b=e
this.c=f},
l2x:function l2x(d,e,f){this.a=d
this.b=e
this.c=f},
l2y:function l2y(d,e,f){this.a=d
this.b=e
this.c=f},
l3t:function l3t(d){this.a=d},
l3w:function l3w(d,e){this.a=d
this.b=e},
l3i:function l3i(d){this.a=d},
l3f:function l3f(d,e){this.a=d
this.b=e},
l39:function l39(d,e){this.a=d
this.b=e},
l2Z:function l2Z(d,e){this.a=d
this.b=e},
l2R:function l2R(d,e){this.a=d
this.b=e},
l3_:function l3_(d,e){this.a=d
this.b=e},
l2N:function l2N(d,e){this.a=d
this.b=e},
l30:function l30(d,e){this.a=d
this.b=e},
l2M:function l2M(d,e){this.a=d
this.b=e},
l31:function l31(d,e){this.a=d
this.b=e},
l2L:function l2L(d,e){this.a=d
this.b=e},
l3e:function l3e(d,e){this.a=d
this.b=e},
l3a:function l3a(d,e){this.a=d
this.b=e},
l3b:function l3b(d,e,f){this.a=d
this.b=e
this.c=f},
l32:function l32(d){this.a=d},
c54:function c54(d,e,f){this.c=d
this.d=e
this.a=f},
jhI:function jhI(d){this.a=d},
jhH:function jhH(d,e,f){this.a=d
this.b=e
this.c=f},
m4t:function m4t(d){this.a=d},
lzu:function lzu(d){this.a=d},
lzv:function lzv(d,e,f){this.a=d
this.b=e
this.c=f},
lzw:function lzw(d){this.a=d},
lzt:function lzt(d,e){this.a=d
this.b=e},
lzs:function lzs(d,e){this.a=d
this.b=e},
lzr:function lzr(d){this.a=d},
lz6:function lz6(d,e,f){this.a=d
this.b=e
this.c=f},
lz5:function lz5(d,e){this.a=d
this.b=e},
lz4:function lz4(d){this.a=d},
lzb:function lzb(d){this.a=d},
lza:function lza(d,e){this.a=d
this.b=e},
lz9:function lz9(d,e){this.a=d
this.b=e},
lz8:function lz8(d,e){this.a=d
this.b=e},
lzc:function lzc(d){this.a=d},
lzq:function lzq(d){this.a=d},
lzo:function lzo(d){this.a=d},
lzp:function lzp(d){this.a=d},
lzh:function lzh(d){this.a=d},
lzg:function lzg(d,e){this.a=d
this.b=e},
lzi:function lzi(d){this.a=d},
lzf:function lzf(d,e){this.a=d
this.b=e},
lzj:function lzj(d){this.a=d},
lze:function lze(d,e){this.a=d
this.b=e},
lzl:function lzl(d){this.a=d},
lzk:function lzk(d){this.a=d},
lzd:function lzd(d,e){this.a=d
this.b=e},
lzm:function lzm(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aWR:function aWR(d,e){this.c=d
this.a=e},
cki:function cki(){this.d=$
this.c=this.a=null},
lA4:function lA4(d){this.a=d},
lzU:function lzU(d){this.a=d},
lzN:function lzN(d,e){this.a=d
this.b=e},
lzV:function lzV(d){this.a=d},
lzM:function lzM(d,e){this.a=d
this.b=e},
lzW:function lzW(d){this.a=d},
lzL:function lzL(d,e){this.a=d
this.b=e},
dr4:function dr4(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
iw3:function iw3(){},
iw4:function iw4(){},
iw2:function iw2(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iw_:function iw_(d,e){this.a=d
this.b=e},
iw0:function iw0(d,e){this.a=d
this.b=e},
iw1:function iw1(d,e){this.a=d
this.b=e},
lOk:function lOk(d){this.a=d},
lNx:function lNx(d){this.a=d},
lLX:function lLX(){},
lLY:function lLY(d){this.a=d},
lLZ:function lLZ(d){this.a=d},
lM9:function lM9(d,e){this.a=d
this.b=e},
lMk:function lMk(d,e){this.a=d
this.b=e},
lNY:function lNY(){},
lFG:function lFG(d){this.a=d},
lFH:function lFH(){},
lGB:function lGB(d,e){this.a=d
this.b=e},
lK5:function lK5(d){this.a=d},
lK9:function lK9(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lKg:function lKg(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lKa:function lKa(d){this.a=d},
lKf:function lKf(d){this.a=d},
lKc:function lKc(d){this.a=d},
lKb:function lKb(d){this.a=d},
lKd:function lKd(d){this.a=d},
lKe:function lKe(){},
lK4:function lK4(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lK6:function lK6(d){this.a=d},
lK7:function lK7(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lK8:function lK8(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lFF:function lFF(d,e,f){this.a=d
this.b=e
this.c=f},
lFE:function lFE(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lFY:function lFY(d,e){this.a=d
this.b=e},
lFX:function lFX(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
epi:function epi(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lVO:function lVO(){},
brv:function brv(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m0s:function m0s(){},
m_e:function m_e(d,e,f){this.a=d
this.b=e
this.c=f},
m_d:function m_d(d,e){this.a=d
this.b=e},
m_f:function m_f(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m_b:function m_b(d,e){this.a=d
this.b=e},
m_c:function m_c(d){this.a=d},
m07:function m07(d){this.a=d},
m_g:function m_g(d){this.a=d},
m_h:function m_h(d){this.a=d},
m_i:function m_i(d){this.a=d},
m14:function m14(d){this.a=d},
m0K:function m0K(d,e){this.a=d
this.b=e},
m0L:function m0L(d){this.a=d},
lZJ:function lZJ(d){this.a=d},
lYz:function lYz(d){this.a=d},
lYM:function lYM(d){this.a=d},
lYA:function lYA(d){this.a=d},
lYB:function lYB(d){this.a=d},
lYX:function lYX(d){this.a=d},
a0G:function a0G(d,e){this.c=d
this.a=e},
iqa:function iqa(d){this.a=d},
JI:function JI(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bRN:function bRN(d,e){this.c=d
this.a=e},
eep:function eep(d){var _=this
_.d=$
_.e=!1
_.f=d
_.c=_.a=null},
kQ1:function kQ1(d){this.a=d},
kQ2:function kQ2(d,e){this.a=d
this.b=e},
kQ0:function kQ0(d,e){this.a=d
this.b=e},
kQ_:function kQ_(d,e,f){this.a=d
this.b=e
this.c=f},
kQ3:function kQ3(d,e){this.a=d
this.b=e},
kPY:function kPY(d){this.a=d},
kPZ:function kPZ(d){this.a=d},
kPX:function kPX(d,e){this.a=d
this.b=e},
kPW:function kPW(d){this.a=d},
kPV:function kPV(d){this.a=d},
mde:function mde(d){this.a=d},
cmw:function cmw(d,e,f){this.c=d
this.d=e
this.a=f},
efh:function efh(){},
kSN:function kSN(d){this.a=d},
eeq:function eeq(d){this.a=d},
d2I(d,e,f,g,h){return new E.Ug(d,h,e,g,f,null)},
d29:function d29(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h},
nKo(d,e,f,g){return new A.d3_(d,g,e,f,null)},
d3_:function d3_(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.x=g
_.a=h},
hwN:function hwN(d,e,f){this.a=d
this.b=e
this.c=f},
ngQ(d,e,f,g,h,i){return new E.a0b(g,h,i,d,e,null,f,null)}},I,E,K,AH,AI,AJ,L,AK,AL,Aa,AM,Ab,H,Z,AN,Ac,Q,Ad,U,AO,AP,AQ,AR,Ae,Af,AS,M,R,P,AT,A_,Ag,AU,Ah,AV,Ai,AW,AX,AY,N,F,V,AZ,B_,B0,B1,W,B2,B3,Aj,B4,Ak,Al,Am,B5,B6,B7,A0,B8,B9,A1,Ba,Bb,Bc,X,An,Ao
J=c[1]
B=c[0]
C=c[2]
Ap=c[1052]
Aq=c[790]
A2=c[1055]
Ar=c[372]
As=c[136]
At=c[615]
G=c[362]
Au=c[976]
S=c[822]
A3=c[947]
Av=c[1071]
Aw=c[1062]
A4=c[1077]
Ax=c[1078]
Ay=c[409]
A5=c[793]
Y=c[1068]
Az=c[181]
A6=c[457]
T=c[361]
AA=c[1085]
AB=c[1087]
AC=c[1027]
A7=c[420]
AD=c[1107]
A8=c[1097]
A9=c[1115]
AE=c[1099]
AF=c[355]
AG=c[1155]
D=c[246]
O=c[241]
A=a.updateHolder(c[55],A)
I=c[1156]
E=c[86]
K=c[975]
AH=c[435]
AI=c[185]
AJ=c[307]
L=c[991]
AK=c[280]
AL=c[258]
Aa=c[391]
AM=c[222]
Ab=c[331]
H=c[988]
Z=c[518]
AN=c[314]
Ac=c[353]
Q=c[221]
Ad=c[994]
U=c[211]
AO=c[1023]
AP=c[356]
AQ=c[1020]
AR=c[1021]
Ae=c[1022]
Af=c[1005]
AS=c[750]
M=c[348]
R=c[330]
P=c[373]
AT=c[997]
A_=c[385]
Ag=c[1050]
AU=c[1044]
Ah=c[255]
AV=c[442]
Ai=c[564]
AW=c[315]
AX=c[1004]
AY=c[210]
N=c[365]
F=c[360]
V=c[382]
AZ=c[276]
B_=c[237]
B0=c[229]
B1=c[1018]
W=c[202]
B2=c[336]
B3=c[1006]
Aj=c[1032]
B4=c[1024]
Ak=c[1025]
Al=c[500]
Am=c[627]
B5=c[340]
B6=c[472]
B7=c[1030]
A0=c[1036]
B8=c[115]
B9=c[638]
A1=c[1041]
Ba=c[1042]
Bb=c[1059]
Bc=c[173]
X=c[1002]
An=c[311]
Ao=c[384]
A.cjs.prototype={
p(){return new A.cjx()}}
A.cjx.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
m(){var x=this.gee(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
cje(){var x=this,w=null,v=x.a
if(v.c.a.c.jF(v.d).length===0)return E.bT9(w,Aw.xc,w,w,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qL(v.c.a.c,v.d,new A.l4o(x),new A.l4p(x),L.lu,w)},
b6k(){return new AY.t8(new A.l4u(this),new A.l4v(this),null)},
cf(){var x=0,w=B.ar(y.H),v=this
var $async$cf=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cI(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fg(null)
return B.ap(null,w)}})
return B.aq($async$cf,w)},
h(d){return new B.bx(new A.l5e(this,d),null,this.a.c.a.c,null)}}
A.bYq.prototype={
h(d){var x=this,w=null,v=x.d,u=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),t=x.c,s=x.e,r=B.d(t.fN(s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.DK(!1,w,A2.rb,new A.ija(x,d),v+", "+t.fN(s),w,w,r,u,w)}}
A.dSu.prototype={
h(d){var x,w,v,u=null,t=this.c,s=t.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),r=B.a([],y._)
for(x=y.cy,w=0;w<3;++w){v=L.j5[w]
r.push(new E.Uh(v,new B.N([t.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),t.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),t.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][v.a],u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x))}return E.nKa(!0,this.e,r,s,this.d,y.W)}}
A.cjo.prototype={
aa(){return"_TaskAction."+this.b}}
A.c54.prototype={
h(d){return new G.a5(new A.jhI(this),null)}}
A.aWR.prototype={
p(){return new A.cki()}}
A.cki.prototype={
gc3(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dp()
v=O.uk(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc3()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bx(new A.lA4(this),null,this.gc3(),null)}}
A.dr4.prototype={
h(d){var x,w=E.bB(d)
if(w==null)w=$.bA()
x=w.a
x=x.ch.cO()>0.4?x.ja(K.ez):x.j9(K.ev)
return AN.i8(E.Js(new G.a5(new A.iw2(this,w.c.x.u(x),C.q.ct(C.d.aM(this.e,480,new A.iw3())+479,480)*480,new A.iw4()),null),null,Am.z2,!0),1.3,0)}}
A.epi.prototype={
h(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=E.bB(a5)
if(a4==null)a4=$.bA()
x=$.dp()
w=B.U(B.an(x),B.aw(x),B.aG(x)+(1-B.b5(x)),0,0,0,0)
x=this.d
v=C.q.ct(C.d.aM(x,480,new A.lVO())+479,480)*480
u=this.c
t=u.aY(v)
s=a4.c.x
r=a4.a
q=r.ch
p=y.p
t=F.D(B.a([B.d(t,a3,a3,a3,a3,a3,a3,a3,a3,a3,s.u(q.cO()>0.4?r.ja(K.ez):r.j9(K.ev)),a3,a3,a3,a3,a3),F.R(new B.aA(r.gyP().C(0.3),!0,Ai.m5,a3),1)],p),C.cl,a3,C.b,C.j,6,a3,a3)
o=B.a([],p)
for(x=G.a_(x,0,y.q),n=J.P(x.a),x=x.b,m=new G.a0(n,x),l=y.O,k=this.e,j=r.p4,i=u.a===H.ao,h=j==null;m.B();){g=m.c
g=g>=0?new B.v(x+g,n.gF()):B.M(B.Y())
f=g.a
e=g.b
g=B.U(B.an(w),B.aw(w),B.aG(w)+f,0,0,0,0)
g=u.gcs()[B.b5(g)-1]
d=u.aY(e)
a0=""+f
a1="today-day-slot-"+a0
if(e===0){if(h)a2=q.cO()>0.4?r.ja(K.op):r.j9(Au.nH)
else a2=j
a1=new B.u(16,2,new B.aA(a2.C(0.7),!0,a3,a3),new G.ay(a1,l))}else a1=new E.bSY(e/v,12,1,C.y,16,a3,new G.ay(a1,l))
if(k){a2=B.U(B.an(w),B.aw(w),B.aG(w)+f,0,0,0,0)
a2=(i?H.ce[B.b5(a2)-1]:u.gcs()[B.b5(a2)-1])[0]}else{a2=B.U(B.an(w),B.aw(w),B.aG(w)+f,0,0,0,0)
a2=i?H.ce[B.b5(a2)-1]:u.gcs()[B.b5(a2)-1]}a0=B.h(B.a([new F.br(1,C.a9,new B.a7(Ay.be,a3,a3,a1,a3),a3),new B.N(a2,a3,s.u(q.cO()>0.4?r.ja(K.ez):r.j9(K.ev)),a3,a3,a3,a3,a3,a3,a3,1,a3,a3,a3,a3,a3,new G.ay("today-day-label-"+a0,l))],p),C.h,a3,C.b,C.j,4,C.c)
o.push(new F.br(1,C.a9,new B.dj(new B.fZ(a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,g+", "+d,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3,a3,a3,a3),!1,!1,a3,!0,!1,a0,a3),a3))}return E.Js(B.h(B.a([t,F.R(F.D(o,C.k,a3,C.b,C.j,0,a3,a3),1)],p),C.k,a3,C.b,C.j,0,C.c),L.iO,AG.axx,!0)}}
A.brv.prototype={
gfh(){var x=this.d
return x===$?this.d=AI.zK(new A.m0s()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.S()},
bg7(d,e,f,g){var x,w=this.c
w.toString
w=B.a2(w,C.aa,y.w).w
x=this.c
if(w.a.a<600){x.toString
w=E.noC(new A.m_e(e,d,g),x,f,g)}else{x.toString
w=E.csw(new A.m_f(this,d,f,e,g),x,!1,g)}return w},
ON(d){var x=B.aZ()===C.bW||B.aZ()===C.b2,w=this.c
w.toString
return AK.ie(w,new B.cH(d,!x,!1,!1,x,C.aO),!1)},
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
return B.ae(E.csw(new A.m07(r),p,!0,y.y),$async$cI)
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
bw(d){return this.bmx(d)},
bmx(d){var x=0,w=B.ar(y.H),v,u=this,t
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
du(d){return this.cHg(d)},
cHg(d){var x=0,w=B.ar(y.H),v=this,u,t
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
hl(){var x,w=this,v=w.a.c
if(v.f){v=v.as
v=(v==null?null:v.ghY())===!0&&w.a.c.jy()}else v=!1
if(v){AM.wr()
v=w.gfh()
x=w.c
x.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=x
E.n5_(v,new D.e(w.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ed(){var x=0,w=B.ar(y.H),v=this,u
var $async$ed=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bw(H.bj),$async$ed)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fc(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ed,w)},
i8(){var x=0,w=B.ar(y.H),v,u=this,t,s
var $async$i8=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.r||s.CW!=null){x=1
break}s=u.c
s.toString
x=3
return B.ae(E.csw(new A.m14(u),s,!1,y.ch),$async$i8)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$i8,w)},
giB(){var x=this.a.c.b.b,w=new D.e(x).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
x=x===H.ao?"\u060c ":" \xb7 "
return E.xb(Al.k4,null,this.gkT(),null,null,w+x+this.ON(C.fa))},
lw(d){var x,w,v=null,u=this.a.c
switch(u.y.a){case 1:u=d.$0()
break
case 2:u=u.b.b
x=B.d(new D.e(u).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=B.d(new D.e(u).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=this.c
w.toString
w=B.d(M.T(w).ghV(),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=new A.d29(x,u,this.a.c.gdV(),w,v)
u=w
break
case 0:u=B.J(v,v,v,I.f0A,!0,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,new D.e(u.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),v,v,!0,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)
break
default:u=v}return u},
h(d){return new B.bx(new A.lZJ(this),null,this.a.c,null)},
aIx(d,e,f){var x,w=null,v=B.d(d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
v=E.d1T(f==null?B.a([this.giB()],y.p):f,!1,w,v)
x=this.c
x.toString
x=B.a2(x,C.aa,y.w).w.a.a
if(x>=1024)x=32
else x=x>=600?24:12
return A.d2I(new B.a7(C.N,w,1,new B.t(new B.C(0,1200,0,1/0),new B.n(new B.K(x,24,x,24),e,w),w),w),w,!0,!0,v)},
aIw(d,e){return this.aIx(d,e,null)}}
A.a0G.prototype={
h(d){return new G.a5(new A.iqa(this),null)}}
A.JI.prototype={
h(d){return B.h(B.a([new A.a0G(this.c,null),E.nK3(this.d,this.e,null)],y.p),C.k,null,C.b,C.j,0,C.c)}}
A.bRN.prototype={
p(){return new A.eep(new B.al(null,y.t))}}
A.eep.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oK()
w=O.uz(x,v.a.c,$.obe())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bx(new A.kQ1(this),null,this.gfw().b,null)}}
A.cmw.prototype={
p(){var x=null,w=y.z
return new A.brv(new F.cC(V.bw,$.a4()),new B.al(x,y.bs),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.efh.prototype={
n8(d){return C.d.ci(L.ia,new A.kSN(d))},
ir(d){return this.cEK(d)},
cEK(d){var x=0,w=B.ar(y.cr),v
var $async$ir=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.gfs()==="en"?K.ajN:new A.eeq(new D.e(B8.hpT(d.gfs())))
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$ir,w)},
mV(d){return!1}}
A.eeq.prototype={
a2Y(d){return this.a.oo(d)}}
A.d29.prototype={
h(d){var x,w=this,v=null,u=E.bB(d)
if(u==null)u=$.bA()
x=B.a([E.nKc(w.r,w.e,w.f,w.d)],y.p)
return E.n6(d,B.Q(new B.t(AH.jm,new B.n(Aa.d3,B.h(x,C.k,v,C.b,C.f,0,C.c),v),v),v,v),u.at.bP,v)}}
A.d3_.prototype={
h(d){var x=E.bB(d)
if(x==null)x=$.bA()
return E.n6(d,this.bDY(d),x.at.U,null)},
bDY(d){var x=null,w=E.bB(d)
if(w==null)w=$.bA()
return M.bC(x,!1,new A.hwN(this,w.a,w),x,x,!0,x,!1,x,x,!1,x,!0,C.r,!1,x,x,x,this.f,x,N.ad,!1,x,this.e,x,x,x,x)}}
var z=a.updateTypes(["A(ha)","Ub(c)","~(k0)","bX<~>()","hu(c)","fg(c)","bfP(c,~(),A)","a5()","bfR(c,W<x>)","kd<l>(c,C)","a09<~>(b(c))","Ug(c)","b9(c,cC,~()?)","kc<a8?>(c,b?)","~(en)","aMU(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","~(el)","~(ek)","hu(c,C)","Ub(c,~(~()))","aWR(c)","~(Um)","~(eT)","~(ef)","JI(c,iF<aX>)","b(JI)","Co(c,jS)","bj(c,Z<V>,b?)","PH(c,e0)","DL(c,bV,Z<V>)","M1(c,Z<V>,b?)","~()","a7X(b)","a5(c,b?)","~(Hm)","E5(c,dU,hL)","bfT(c,hH)","aMR(c,b?)","~(rb)","wh(dD)","hn(c,b?)","~(bV)"])
A.l4o.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c.c
v.toString
v=E.bB(v)
if(v==null)v=$.bA()
w=w.a.c.c
w.toString
w=E.bB(w)
if(w==null)w=$.bA()
return B.d(e,x,x,x,x,x,x,x,x,x,v.c.x.u(w.a.x),C.a1,x,x,x,x)},
$S:59}
A.l4p.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
v=v.cZ(x)
w=t[0]
return E.d2u(null,x==="maya",e.c,v,t[3],u,w)},
$S:z+15}
A.l4u.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mo(x.d,d)},
$S:1}
A.l4v.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.D(B.a([F.R(E.PI(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,S.pG,x),1),E.xb(AC.qd,x,f,x,x,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,10,x,x)},
$S:z+12}
A.l5e.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.l5b(x,v,this.b),null,v,null)},
$S:12}
A.l5b.prototype={
$2(a9,b0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Estimate (minutes)",g="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",f="\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e="Sch\xe4tzung (Minuten)",d=this.a,a0=this.b,a1=d.a.c.a.c.jF(a0.b.a),a2=d.a.c.a.c.x===H.h8,a3=B.a2(this.c,C.aa,y.w).w.a.a>=600,a4=a0.b,a5=a0.c?a0.jl(new D.e(d.a.c.a.c.b.b)):C.dE,a6=d.a.c,a7=a6.a.c.b.b,a8=B.d(new D.e(a7).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
a8=E.d1T(C.aD,!1,E.xb(A4.G1,i,d.giv(),i,i,new D.e(a7).j("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),a8)
if(a2)a6=a3?i:d.b6k()
else{a6=a6.ON(C.cT)
a7=B.d(new D.e(d.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
a6=E.nKm(E.Ua(a7,!1,Y.pl,i,a0.ghY()?d.a.c.gic():i),a6)}a7=d.a.c.a.c
x=a7.x
a7=a7.b.b
w=y.p
a7=B.a([E.ngS(new A.l4A(d),x.a,B.a([B.d(new D.e(a7).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),B.d(new D.e(a7).pL(a1.length),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)],w))],w)
if(a2){a0=B.a([d.cje()],w)
if(a3)a0.push(d.b6k())
C.d.D(a7,a0)}else{x=E.hvG(a4.a,0)
v=new D.e(d.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
v=E.PI(i,!1,d.gee(),!0,i,a5.v(0,"title"),i,i,i,i,i,i,i,v,1,i,!1,new A.l4B(d,a0),i,i,i,i,i,i,S.pG,i)
u=new D.e(d.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.PI(i,!1,d.giP(),!0,i,i,i,i,i,i,i,i,i,u,5,3,!1,new A.l4C(d,a0),i,i,i,i,i,i,S.pG,i)
t=new D.e(d.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
s=y.s
r=B.a([],s)
for(q=0;q<3;++q)r.push(H.bh[q].a)
p=d.a.c.a.c
o=y.N
r=E.ngL(i,a5.v(0,"project"),i,p.gkX(),t,new A.l4N(a0,a4),r,!0,a4.d,o)
t=d.a.c.a.c.b.b
p=new D.e(t).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(t).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=new D.e(t).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
s=B.a([],s)
for(q=0;q<5;++q)s.push(H.bS[q].a)
m=d.a.c.a.c
o=E.ngL(t,a5.v(0,"assignee"),n,m.gkU(),p,new A.l4Y(a0,a4),s,!0,a4.e,o)
s=new D.e(d.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.U(2020,1,1,0,0,0,0)
m=B.U(2040,12,31,0,0,0,0)
m=E.nJX($.dp(),a5.v(0,"due"),p,s,m,a0.gqJ(),a4.f)
s=new D.e(d.a.c.a.c.b.b).j(h,g,f,e)
p=a5.v(0,"estimate")
n=C.q.G(a4.r,5,480)
t=d.a.c.a.c.b.b
l=new D.e(t).j(h,g,f,e)
t=new D.e(t).I4(new D.e(t).j(h,g,f,e),!1)
k=d.a.c.a.c.b.b
s=E.bSN(new B.a7(C.F,i,i,E.nKd(t,new D.e(k).I4(new D.e(k).j(h,g,f,e),!0),480,5,new A.l55(a0,a4),l,5,n),i),!0,p,i,!1,s,!1)
p=d.a.c.a.c.b.b
n=E.bSN(new A.dSu(new D.e(p),a4.w,new A.l56(a0,a4),i),!0,i,i,!1,new D.e(p).j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),!1)
p=new D.e(p).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
l=B.a([],w)
for(t=a4.x.a,q=0;q<3;++q){j=H.hR[q]
k=new D.e(d.a.c.a.c.b.b)
l.push(new E.bSC(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),t.k(0,j),new A.l57(a0,j),i))}t=E.bSN(AW.hX(l,V.av,C.w,8,8),!0,i,i,!1,p,!1)
p=d.a.c.a.c.b.b
l=a4.z
p=B.a([E.nJS(!1,B.d(new D.e(p).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),!1,new A.l58(a0,a4),a4.y),K.Ay,new E.M1(B.d(new D.e(p).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,i,i,i,!1,!1,i,i,l,new A.l59(a0,a4),K.b6n,i)],w)
if(l){l=d.a.c.a.c.b.b
p.push(new A.bYq(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a4.Q,new A.l5a(a0),i))}C.d.D(a7,B.a([new B.a7(C.F,i,i,x,i),v,u,r,o,m,s,n,t,E.Js(B.h(p,C.k,i,C.b,C.j,5,C.c),i,Am.z2,!1)],w))}return F.pM(!1,A.d2I(B.h(a7,C.k,i,C.b,C.j,14,C.c),a6,!1,!0,a8),new A.l4D(d),y.cM)},
$S:z+13}
A.l4D.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.l4A.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B7.lo[d]
x.W()
return null},
$S:2}
A.l4B.prototype={
$1(d){return this.b.oX(d,this.a.a.c.a.c.b.b)},
$S:1}
A.l4C.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.l4N.prototype={
$1(d){var x=this.a
x.b=this.b.oH(d)
x.W()
return null},
$S:1}
A.l4Y.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.l55.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:2}
A.l56.prototype={
$1(d){var x=this.a
x.b=this.b.oG(d)
x.W()
return null},
$S:z+14}
A.l57.prototype={
$1(d){return this.a.na(this.b)},
$S:3}
A.l58.prototype={
$1(d){var x=this.a
x.b=this.b.n3(d)
x.W()
return null},
$S:3}
A.l59.prototype={
$1(d){var x=this.a
x.b=this.b.ni(d)
x.W()
return null},
$S:3}
A.l5a.prototype={
$1(d){var x=this.a
x.b=x.b.oI(d)
x.W()
return null},
$S:2}
A.ija.prototype={
$0(){return this.blJ()},
blJ(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new E.Um(C.q.ct(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(E.csw(new A.ij9(t,s),r,!1,y.q),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.ij9.prototype={
$1(d){return new Ah.fg(new A.ij8(this.a,this.b,d),null)},
$S:z+5}
A.ij8.prototype={
$2(d,e){var x,w=null,v=this.b,u=v.d,t=B.d(u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),s=this.a
u=B.Q(E.nKk(1,new A.ij5(s,e),u,s.a),w,w)
v=v.c
x=this.c
return E.bfN(B.a([E.bfH(B.d(v.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,new A.ij6(x)),E.Ua(B.d(v.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),!1,w,w,new A.ij7(s,x))],y.p),u,t)},
$S:z+19}
A.ij5.prototype={
$1(d){return this.b.$1(new A.ij4(this.a,d))},
$S:z+21}
A.ij4.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ij6.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.ij7.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aR(x.a*60+x.b)
return null},
$S:0}
A.kgq.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d))},
$S:4}
A.l4j.prototype={
$1(d){var x=this.a.f.gbd()
return x==null?null:x.iS()},
$S:96}
A.l4i.prototype={
$1(d){return A.nlg(new A.l4f(this.a))},
$S:103}
A.l4f.prototype={
$1(d){var x=this.a
return new B.bx(new A.l4c(x),null,x.a.c,null)},
$S:139}
A.l4c.prototype={
$2(d,e){return new G.a5(new A.l49(this.a),null)},
$S:z+33}
A.l49.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.l3V(w,x),new A.l3W(),new A.l3X(w),new A.l41(w,x),454,new A.l42(w),v,null,y.N)},
$S:z+9}
A.l42.prototype={
$1(d){if(d==null)this.a.a.c.fg(null)},
$S:63}
A.l41.prototype={
$1(d){var x=this.a
return x.gfh().rF(A.oz7(x),this.b)},
$S:7}
A.l3W.prototype={
$1(d){return E.ngO(d,null,y.H)},
$S:z+10}
A.l3V.prototype={
$2(d,e){var x=this.a
return x.gfh().rt(new G.a5(new A.l3S(e,x),null),this.b)},
$S:85}
A.l3S.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.cjs(this.b,x,new G.ay(x,y.O))}return x},
$S:10}
A.l3X.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.d1T(C.aD,!1,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.eq&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.d2I(A.oH4(AZ.oY(E.bT9(w,Ap.Le,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+11}
A.l3l.prototype={
$0(){return A.nQ9(this.a)},
$S:0}
A.l3o.prototype={
$1(d){return d.lm()},
$S:z+2}
A.l3L.prototype={
$0(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=o.a.c.b.b,m=new D.e(n).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
n=E.nK9(new D.e(n).j("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),o.e,m,new A.l3C(o),new D.e(n).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"))
m=B.a([],y.r)
x=o.a.c
if(!x.e){w=x.b.b
v=new D.e(w).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
x=new D.e(w).dL(x.c.giZ())
m.push(new B.a1h(A.oyZ(o),v+" ("+x+")"))}x=o.a.c
w=x.e
x=x.b.b
x=w?new D.e(x).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(x).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen")
m.push(new B.a1h(new A.l3D(o),x))
x=o.a.c
if(x.e)m.push(new B.a1h(x.goq(),new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen")))
x=o.a.c
w=x.e
x=x.b.b
x=w?new D.e(x).or(q.b.a.a):new D.e(x).oo(q.c.length)
v=o.c
v.toString
v=E.bB(v)
if(v==null)v=$.bA()
u=o.c
u.toString
u=E.bB(u)
if(u==null)u=$.bA()
t=y.p
w=B.a([n,new A.c54(m,!1,p),B.J(p,p,p,B.d(x,p,p,p,p,p,p,p,p,p,v.c.e.u(u.a.w),p,p,p,p,p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)],t)
if(o.a.c.e)w.push(new B.a7(C.F,p,1,A.oyT(o),p))
n=q.c
if(n.length===0){n=q.d
m=o.a
if(n){x=m.c
v=new D.e(x.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
s=v
v=x
x=s}else{x=m.c
v=new D.e(x.b.b).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
s=v
v=x
x=s}x=B.d(x,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
v=v.b
if(n){m.toString
u=new D.e(v.b).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck.")}else{m.toString
u=new D.e(v.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an.")}u=B.d(u,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
if(n){m.toString
m=new D.e(v.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen")}else m=p
m=m==null?p:B.d(m,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(E.bT9(m,p,u,n?A.oz1(o):p,x))}else{m=B.a([],t)
for(x=n.length,r=0;r<n.length;n.length===x||(0,B.H)(n),++r)C.d.D(m,B.a([K.Ay,new B.aI(new A.l3E(o,n[r]),p)],t))
w.push(E.Js(B.h(m,C.k,p,C.b,C.j,0,C.c),p,C.H,!1))}return B.h(w,C.k,p,C.b,C.j,10,C.c)},
$S:288}
A.l3C.prototype={
$1(d){var x=this.a.a.c
new A.l3y(d).$1(x.c)
x.W()
return null},
$S:1}
A.l3y.prototype={
$1(d){return d.c=this.a},
$S:z+2}
A.l3D.prototype={
$0(){return this.a.a.c.p_()},
$S:0}
A.l3E.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=y.N,m=this.b,l=m.a
if(!T.fI(o.a.c.d,n).a.k(0,l)){x=o.a.c.as
w=(x==null?p:x.b.a)===l}else w=!0
x=o.c
x.toString
x=E.bB(x)
v=(x==null?$.bA():x).a
x=w?B.dI(v.fy.C(0.12),v.Q):p
u=w?v.id:C.E
t=o.a.c
s=B.d(D.aW(m.b,t.b.b),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
t=t.c7(m.d)
r=o.a.c.b.b
q=r===H.ao?"\u060c ":" \xb7 "
r=new D.e(r).hK(m.f)
t=B.d(t+q+B.jG(r," ","\xa0"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=o.a.c
if(r.e){q=B.b6(T.fI(r.d,n).a.k(0,l)?Av.tz:Af.pk,p,p,p,p,p,p,p,p,p,p,18,p,p)
r=q}else r=new E.u4(!m.y,p,8,p)
s=F.R(E.DK(!1,p,r,new A.l3x(o,m),p,!1,p,t,s,p),1)
n=B.cu([l],n)
t=o.a.c.b.b
m=new D.e(t).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return B.J(p,p,p,new B.ad(new B.ai(x,p,new B.iS(C.p,new B.au(u,3,C.O,-1),C.p,C.p),p,p,p,p,C.V),C.S,new B.n(I.cn1,F.D(B.a([s,A.oz4(o,n,m+(t===H.ao?"\u060c ":" \xb7 ")+l)],y.p),C.h,p,C.b,C.j,0,p,p),p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,C.o,p)},
$S:326}
A.l3x.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mC(v.a):x.du(v)},
$S:0}
A.l2s.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.A)
for(x=J.P(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.ngN(!0,new A.l2r(v,this.c),t,u)},
$S:z+8}
A.l2r.prototype={
$3(d,e,f){var x=new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr")
return E.xb(A5.nT,null,this.b?null:e,f,null,x)},
$S:z+6}
A.l2u.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+0}
A.l2v.prototype={
$1(d){return d.y},
$S:z+0}
A.l2w.prototype={
$0(){return A.bpX(this.a,this.b,I.fsU,this.c)},
$S:0}
A.l2x.prototype={
$0(){return A.bpX(this.a,this.b,I.fsX,this.c)},
$S:0}
A.l2y.prototype={
$0(){return A.bpX(this.a,this.b,I.ft_,this.c)},
$S:0}
A.l3t.prototype={
$3(d,e,f){return E.xb(A5.nT,null,e,f,null,this.a)},
$S:z+6}
A.l3w.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.l3i.prototype={
$0(){return A.l2A(this.a)},
$S:9}
A.l3f.prototype={
$1(d){return new Ah.fg(new A.l39(this.a,this.b),null)},
$S:z+5}
A.l39.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.b,p=new D.e(q.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),o=this.a,n=o.a,m=B.a([],y.P)
for(x=y.aj,w=0;w<3;++w){v=L.iX[w]
u=new D.e(q.a.c.b.b)
m.push(new E.pT(v,[u.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],x))}p=E.aMW(m,p,new A.l2Z(o,e),n,y.b3)
n=new D.e(q.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
m=o.b
x=B.a([],y.o)
for(u=y.g,w=0;w<3;++w){v=L.j0[w]
t=new D.e(q.a.c.b.b)
x.push(new E.pT(v,[t.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),t.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),t.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],u))}u=y.p
m=B.a([p,E.aMW(x,n,new A.l3_(o,e),m,y.B)],u)
n=new D.e(q.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
x=y.s
p=B.a([],x)
for(w=0;w<3;++w)p.push(H.bh[w].a)
t=q.a.c
s=y.N
p=E.ngK(r,r,t.gkX(),n,new A.l30(o,e),p,r,o.c,s)
t=new D.e(t.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
x=B.a([],x)
for(w=0;w<5;++w)x.push(H.bS[w].a)
return B.h(B.a([new U.hI(m,180,12,r),new U.hI(B.a([p,E.ngK(r,r,q.a.c.gkU(),t,new A.l31(o,e),x,r,o.d,s)],u),180,12,r)],u),C.k,r,C.b,C.f,12,C.c)},
$S:125}
A.l2Z.prototype={
$1(d){return this.b.$1(new A.l2R(this.a,d))},
$S:z+16}
A.l2R.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.l3_.prototype={
$1(d){return this.b.$1(new A.l2N(this.a,d))},
$S:z+17}
A.l2N.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.l30.prototype={
$1(d){return this.b.$1(new A.l2M(this.a,d))},
$S:17}
A.l2M.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.l31.prototype={
$1(d){return this.b.$1(new A.l2L(this.a,d))},
$S:17}
A.l2L.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.l3e.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.a1h(new A.l3a(x,d),new D.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen")),new B.a1h(new A.l3b(this.a,x,d),new D.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"))],y.r)},
$S:1559}
A.l3a.prototype={
$0(){A.nQ9(this.a)
this.b.$0()},
$S:0}
A.l3b.prototype={
$0(){var x=this.b.a.c
new A.l32(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.l32.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+2}
A.jhI.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=E.bB(d)
if(j==null)j=$.bA()
x=this.a
w=x.c
v=J.cw(w)
u=v.ci(w,new A.jhH(j,d,(e.b-6*(v.gag(w)-1))/v.gag(w)))
t=B.a([],y.j)
for(s=G.a_(w,0,y.F),r=J.P(s.a),s=s.b,q=new G.a0(r,s),x=x.d;q.B();){p=q.c
p=p>=0?new B.v(s+p,r.gF()):B.M(B.Y())
o=p.b
p=x&&p.a===v.gag(w)-1
n=o.b
m=o.a
if(p)t.push(new E.B6(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,!1,!1,K.a1w,k))
else t.push(new E.B6(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,!1,!1,K.Oc,k))}if(u)x=B.h(t,C.k,k,C.b,C.j,6,C.c)
else{x=B.a([],y.p)
for(w=t.length,l=0;l<t.length;t.length===w||(0,B.H)(t),++l)x.push(new F.br(1,C.a9,t[l],k))
x=F.D(x,C.h,k,C.b,C.j,6,k,k)}return x},
$S:50}
A.jhH.prototype={
$1(d){var x=null,w=B.bf(x,x,x,x,x,x,x,x,x,this.a.c.e,d.b),v=this.b,u=v.q(y.I).w
v=B.S(v,C.z)
v=v==null?x:v.gR()
return W.ks(x,w,u,v==null?C.x:v)+48>this.c},
$S:1560}
A.m4t.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.C(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+18}
A.lzu.prototype={
$0(){return this.a.a.c.jV(-1)},
$S:0}
A.lzv.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.c
s.toString
s=E.bB(s)
if(s==null)s=$.bA()
t=t.c
t.toString
t=E.bB(t)
if(t==null)t=$.bA()
x=s.c.c.u(t.a.at)
t=this.b
s=B.bf(u,u,u,u,u,u,u,u,u,x,t)
w=d.q(y.I).w
v=B.S(d,C.z)
v=v==null?u:v.gR()
return B.d(W.ks(u,s,w,v==null?C.x:v)<=e.b?t:C.A.k8(this.c," \u2013 "," \u2013\n"),u,u,u,u,u,u,u,u,u,x,C.a1,u,u,u,u)},
$S:100}
A.lzw.prototype={
$0(){return this.a.a.c.jV(1)},
$S:0}
A.lzt.prototype={
$0(){return new G.a5(new A.lzs(this.a,this.b),null)},
$S:z+7}
A.lzs.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=e.b,p=q>=740,o=this.a.a,n=this.b,m=y.p,l=B.a([],m)
for(x=0;x<2;++x){w=Ad.eL[x]
v=new D.e(n.a.c.b.b)
l.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}u=E.ngS(new A.lzr(n),o,l)
t=E.Js(A.oCE(n),r,r,!1)
l=B.a([],m)
if(p)l.push(F.D(B.a([F.R(u,1),new B.u(360,r,t,r)],m),C.h,r,C.b,C.j,24,r,r))
else C.d.D(l,B.a([u,t],m))
switch(o){case 0:q=A.oCA(n)
n=A.oCz(n,p)
q=p?F.D(B.a([F.R(q,5),F.R(n,6)],m),C.v,r,C.b,C.j,24,r,r):B.h(B.a([q,n],m),C.k,r,C.b,C.j,18,C.c)
break
case 1:q=p?(q-24)/2:r
s=A.oxM(n)
if(q==null){q=B.a([new U.hI(A.nPg(n),150,12,r),A.nOY(n)],m)
if(s!=null)q.push(s)
q.push(A.nOC(n,220))}else{o=B.aL(A.nPg(n),y.l)
if(s!=null)o.push(s)
q=B.a([new U.hI(o,150,12,r),new U.hI(B.a([A.nOY(n),A.nOC(n,Math.max(220,q*7/12-48))],m),300,24,r)],m)}q=B.h(q,C.k,r,C.b,C.j,16,C.c)
break
default:q=r}l.push(q)
return B.h(l,C.k,r,C.b,C.j,16,C.c)},
$S:16}
A.lzr.prototype={
$1(d){var x=this.a.a.c
x.w=Ad.eL[d]
x.W()
return null},
$S:2}
A.lz6.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
o=(o==null?C.x:o).a_(1)
x=this.a
w=B.a([new D.e(x.a.c.b.b).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=this.b,u=this.c,t=0;t<7;++t){s=x.a.c.b.b
r=v[t]
w.push(new D.e(s).gcs()[B.b5(r)-1]+" "+new D.e(s).aY(u[t]))}q=C.d.aD(w,", ")
return B.J(p,p,p,new B.a6(!0,new A.dr4(new D.e(x.a.c.b.b),v,u,e.b/o<290,p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)},
$S:117}
A.lz5.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:113}
A.lz4.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:92}
A.lzb.prototype={
$0(){return A.lz7(this.a)},
$S:9}
A.lza.prototype={
$1(d){return new A.aWR(this.a.a.c,this.b)},
$S:z+20}
A.lz9.prototype={
$1(d){return B.a([new B.a1h(new A.lz8(this.b,d),new D.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"))],y.r)},
$S:1561}
A.lz8.prototype={
$0(){var x=this.a.gbd()
x=x==null?null:x.a.c.oy(x.gc3())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lzc.prototype={
$0(){return A.lzn(this.a)},
$S:9}
A.lzq.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bfN(B.a([E.bfH(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lzo(d)),E.kE(B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lzp(d))],y.p),x,v)},
$S:z+1}
A.lzo.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.lzp.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.lzh.prototype={
$1(d){var x=this.a
new A.lzg(x,d).$0()
x.W()
return null},
$S:z+22}
A.lzg.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lzi.prototype={
$1(d){var x=this.a
new A.lzf(x,d).$0()
x.W()
return null},
$S:8}
A.lzf.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lzj.prototype={
$1(d){var x=this.a
new A.lze(x,d).$0()
x.W()
return null},
$S:z+23}
A.lze.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lzl.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(5+d*55)*60)},
$S:4}
A.lzk.prototype={
$1(d){var x=this.a
new A.lzd(x,d).$0()
x.W()
return null},
$S:8}
A.lzd.prototype={
$0(){return this.a.e=C.i.a3(5+this.b*55)*60},
$S:0}
A.lzm.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=x.d,r=y.p
return e.b>=720?F.D(B.a([F.R(v,6),F.R(B.h(B.a([u,t,s],r),C.k,w,C.b,C.j,20,C.c),5)],r),C.v,w,C.b,C.j,24,w,w):B.h(B.a([u,v,t,s],r),C.k,w,C.b,C.j,16,C.c)},
$S:50}
A.lA4.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc3(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qN(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nJY($.dp(),p.v(0,"start"),m,o,l,q.gpE(),n)
l=p.v(0,"end")
l=E.Js(E.bSN(new A.bYq(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.lzU(t),u),!0,l,u,!1,u,!1),u,C.H,!1)
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.G)
for(x=y.c9,w=0;w<3;++w){v=H.bh[w]
m.push(new E.pT(v.a,D.aW(v.b,s),x))}s=E.aMW(m,o,new A.lzV(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
o=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,l,s,E.PI(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,o,u,u,q,4,2,!1,new A.lzW(t),u,u,u,u,u,u,S.pG,u)],y.p),C.k,u,C.b,C.f,10,C.c)},
$S:88}
A.lzU.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.lzN(x,d).$0()
w.W()
return null},
$S:2}
A.lzN.prototype={
$0(){return this.a.gc3().c=this.b},
$S:0}
A.lzV.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.lzM(x,d).$0()
w.W()
return null},
$S:1}
A.lzM.prototype={
$0(){return this.a.gc3().d=this.b},
$S:0}
A.lzW.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.lzL(x,d).$0()
w.W()
return null},
$S:1}
A.lzL.prototype={
$0(){return this.a.gc3().e=this.b},
$S:0}
A.iw3.prototype={
$2(d,e){return e>d?e:d},
$S:40}
A.iw4.prototype={
$2$align(d,e){var x,w=null,v=e==null?C.h:e,u=B.a([],y.p)
for(x=0;x<7;++x)u.push(new F.br(1,C.a9,d.$1(x),w))
return F.D(u,v,w,C.b,C.j,0,w,w)},
$1(d){return this.$2$align(d,null)},
$S:1562}
A.iw2.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=v.c,t=x.b,s=As.a8r(d,v.e,e.b/7-2,t,u),r=u.j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden"),q=u.a===H.ao?"\u060c ":" \xb7 ",p=x.c,o=x.d
return B.h(B.a([B.d(r+q+u.aY(0)+"\u2013"+u.aY(p),w,w,w,w,w,w,w,w,w,t,w,w,w,w,w),o.$2$align(new A.iw_(s,t),C.cl),o.$1(new A.iw0(v,p)),o.$2$align(new A.iw1(v,t),C.v)],y.p),C.k,w,C.b,C.j,6,C.c)},
$S:16}
A.iw_.prototype={
$1(d){var x=null
return B.d(this.a.a[d],x,x,1,x,x,x,x,!1,x,this.b,C.a1,x,x,x,x)},
$S:359}
A.iw0.prototype={
$1(d){var x=null
return B.Q(new B.u(x,102,E.nK5(C.y,1,x,this.a.e[d]/this.b,20,x,20),x),x,x)},
$S:673}
A.iw1.prototype={
$1(d){var x=null,w=this.a,v=w.c,u=w.d
w=w.f?C.A.cW(v.JR(u[d]),0,1):v.JR(u[d])
return B.d(w,x,x,x,x,x,x,x,x,x,this.b,C.a1,x,x,x,x)},
$S:359}
A.lOk.prototype={
$0(){return new G.a5(new A.lNx(this.a),null)},
$S:z+7}
A.lNx.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=null,b0=B.S(b1,C.z)
b0=b0==null?a9:b0.gR()
b0=(b0==null?C.x:b0).a_(1)
x=B.S(b1,C.z)
x=x==null?a9:x.gR()
w=32*C.i.G((x==null?C.x:x).a_(1),1,1.25)
x=this.a
v=x.a.c.gnR()
u=new D.e(x.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
t=y.p
s=B.a([],t)
if(v.length===0)s.push(E.DK(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=v.length,q=0;p=v.length,q<p;v.length===r||(0,B.H)(v),++q)s.push(A.oDK(x,v[q]))
r=x.a.c.b.b
o=B.d(new D.e(r).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
r=p===0?a9:new D.e(r).o1(new B.aV(v,new A.lLX(),B.aN(v).l("aV<1>")).gag(0),v.length)
r=r==null?a9:B.d(r,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s.push(E.DK(!1,AA.ahm,I.dCP,new A.lLY(x),a9,a9,a9,r,o,a9))
n=new A.JI(u,s,48,AT.il)
m=x.a.c.go2()
s=new D.e(x.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
u=B.a([],t)
if(m.length===0)u.push(E.DK(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=G.a_(m,0,y.a5),p=J.P(r.a),r=r.b,o=new G.a0(p,r);o.B();){l=o.c
l=l>=0?new B.v(r+l,p.gF()):B.M(B.Y())
k=l.a
j=l.b
l=m.length
i=new D.e(x.a.c.b.b).nQ(j)
h=x.a.c
g=h.b.b
f=j.a
g=D.aW(f[3],g)
u.push(A.nRS(x,k===0,k===l-1,"today-blocks-lead-"+k,h.c7(f[4]),i,g))}u.push(E.DK(!1,a9,I.dE4,new A.lLZ(x),a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
e=new A.JI(s,u,48,A1.ny)
d=x.a.c.gmO()
u=new D.e(x.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
s=B.a([],t)
if(d.length===0)s.push(E.DK(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=d.length,p=y.w,o=y.O,q=0;q<d.length;d.length===r||(0,B.H)(d),++q){a0=d[q]
l=x.a.c.b.b
i=D.aW(a0.b,l)
l=new D.e(l).gcs()[B.b5(a0.f)-1]
h=x.c
h.toString
h=B.a2(h,C.z,p)
h=h==null?a9:h.w
h=h==null?a9:h.gR()
if((h==null?C.x:h).a_(1)>=1.5)h="\n"
else h=x.a.c.b.b===H.ao?"\u060c ":" \xb7 "
s.push(new E.M1(new B.N(i,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.N(l+h+x.a.c.c7(a0.d),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.c4(I.dk9,24,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,new G.ay("today-later-lead-"+a0.a,o)),a9,new A.lM9(x,a0),a9,!1,a9,a9,!1,a9,K.a1Q,a9))}a1=new A.JI(u,s,48,A1.nA)
u=new D.e(x.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
s=B.a([],t)
for(q=0;q<5;++q){a2=H.bS[q]
r=a2.a
p=x.a.c
l=p.b.b
i=a2.b
h=D.aW(i,l)
l=D.aW(i,l)
a3=p.jk(r)
A:{if(a3!=null){p=x.a.c.b.b
p=D.aW(a3.b,p)
break A}p=new D.e(x.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}s.push(new E.M1(new B.N(l,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.N(p,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.a6(!0,new B.u(24,24,new B5.GS(C.K,w,w,w,w,B6.eF,new E.bfG(h,w,new G.ay("today-team-lead-"+r,o)),a9),a9),a9),a9,a9,a9,!1,a9,a9,!1,a9,K.a1Q,a9))}a4=new A.JI(u,s,48,A1.ma)
u=x.a.c
a5=u.z.a[0]
u=u.jv(H.iS)
a6=O.ll(new A.lMk(x,a5),x.a.c.a.e.$0(),u,y.k)
u=new A.lNY()
a7=new G.cp(A.oEx(x),x.w)
a8=new G.cp(A.oDx(x),x.y)
s=x.a.c.b.b
r=$.dp()
p=new D.e(s).gcs()[B.b5(r)-1]
o=s===H.ao?"\u060c ":" \xb7 "
r=B.d(p+o+new D.e(s).hK(r),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s=x.c
s.toString
s=E.bB(s)
if(s==null)s=$.bA()
p=new D.e(x.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
o=x.c
o.toString
o=E.bB(o)
if(o==null)o=$.bA()
l=x.c
l.toString
l=E.bB(l)
if(l==null)l=$.bA()
l=B.a([B.h(B.a([new E.Jt(r,s.a.x,1,a9),B.J(a9,a9,a9,B.d(p,a9,a9,a9,a9,a9,a9,a9,a9,a9,o.c.b.u(l.a.w),a9,a9,a9,a9,a9),!1,a9,a9,a9,a9,a9,!1,a9,!1,a9,a9,!0,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,C.o,a9)],t),C.v,a9,C.b,C.j,4,C.c)],t)
if(b2.b>=580*b0)C.d.D(l,B.a([R.lT(a9,B.a([new R.fu(a9,a9,B.a([a7,C.an,a8],t))],y.S),A8.YU,P.dC,P.fE),A.oDF(x,n,a4,v.length!==0),F.D(B.a([F.R(u.$1(B.a([e,a1],t)),1),F.R(a6,1)],t),C.v,a9,C.b,C.j,20,a9,a9)],t))
else C.d.D(l,B.a([a7,a8,B.iy(new G.cp(n,x.x),a9,a9,a9),e,a4,a6,a1],t))
return u.$1(l)},
$S:10}
A.lLX.prototype={
$1(d){return d.y},
$S:z+0}
A.lLY.prototype={
$0(){return this.a.bw(H.d7)},
$S:0}
A.lLZ.prototype={
$0(){return this.a.bw(H.fb)},
$S:0}
A.lM9.prototype={
$0(){return this.a.du(this.b)},
$S:0}
A.lMk.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=this.a,k=new D.e(l.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),j=B.a([],y.p),i=this.b,h=J.cw(i)
if(h.gaT(i))j.push(E.DK(!1,m,m,m,m,m,m,m,B.d(new D.e(l.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m))
for(x=G.a_(i,0,y.n),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=e.b;v.B();){t=v.c
t=t>=0?new B.v(x+t,w.gF()):B.M(B.Y())
s=t.a
r=t.b
t=h.gag(i)
q=l.a.c.b.b
p=r.a
o=p[0]
u.toString
o=new D.e(q).oW(o,u)
q=l.a.c
q=new D.e(q.b.b).l5(r,q.cZ(p[3]))
n=l.a.c.b.b
j.push(A.nRS(l,s===0,s===t-1,"today-feed-lead-"+s,D.aW(p[4],n),o,q))}return new A.JI(k,j,48,Ba.pM)},
$S:z+24}
A.lNY.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,16,C.c)},
$S:60}
A.lFG.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=y.p,m=B.a([],n)
for(x=G.a_(d.d,0,y.l),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=d.e,t=this.a,s=y.v;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.Y())
q=B.a([],n)
if(r.a>0){p=t.c.q(s)
p=p==null?o:p.w.c
if(p==null)p=$.bA()
q.push(new B.n(new B.af(u,0,8,0),new B.aA(p.a.ay,!0,Ai.m5,o),o))}q.push(r.b)
C.d.D(m,q)}return E.Js(B.h(m,C.k,o,C.cU,C.f,0,C.c),d.a,A_.b1,!1)},
$S:z+25}
A.lFH.prototype={
$3$level(d,e,f){var x=f?P.fE:P.m7
return R.lT(null,B.a([new R.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A8.YU,P.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:175}
A.lGB.prototype={
$2(d,e){var x=null,w=y.be
return new E.Co(this.a,new B.n(new B.K(0,0,0,B.a2(d,C.hv,y.w).w.f.d),AL.EI(G.er(!0,B.Q(new B.n(Aa.d3,Az.F7(C.K,new B.aI(this.b,x),x,new B.bk(y.m.a(e.a),new B.bl(0.96,1,w),w.l("bk<bK.T>"))),x),x,x),!0,!1,C.H,!0,!0),d,!0,!1,!1,!1),x),x)},
$S:z+26}
A.lK5.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+0}
A.lK9.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.ae(A.oE3(t,new A.lKg(r,t,44*C.i.G(s,1,1.6),s,v.d)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o3(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lKg.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([E.kE(B.d(new D.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,!1,q,new A.lKa(d))],y.p),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new Ab.bV(D.aW(t.b,s.b.b),q,q,q,q,B.a([s.c7(t.d)],v),q,!0,t.a))}return E.bfN(m,Ab.qC(!0,j,q,new A.lKb(n),new A.lKc(n),q,q,new A.lKd(l),new A.lKe(),l*k,q,new A.lKf(d),q,p),o)},
$S:z+1}
A.lKa.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lKf.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aR(x)
return null},
$S:z+41}
A.lKc.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return E.PI(x,!1,e.a,!0,x,x,e.b,x,x,x,new D.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,!1,x,e.c,x,Al.k4,new D.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,S.pG,x)},
$S:z+28}
A.lKb.prototype={
$1(d){var x=null
return new B.n(Z.aX,B.d(new D.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.lKd.prototype={
$3(d,e,f){var x=null,w=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.a08(f.k(0,C.t),this.a,x,x,!1,w,!0,f,x)},
$S:z+29}
A.lKe.prototype={
$3(d,e,f){return B.h(B.a([e,new F.at(1,C.R,E.Js(f,null,A_.b1,!1),null)],y.p),C.k,null,C.b,C.f,8,C.c)},
$S:121}
A.lK4.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dX(s.a)
x=new D.e(t).of(s)
u=new D.e(u.a.c.b.b).oO(x)
t=w.e
t=w.d?t.gkg():t.ax
return new B.he(B.J(v,v,v,Ac.cK(C.F,B.d(x,L.ji,v,v,v,v,v,v,v,v,w.c.w.lo(t,46,1.1),v,C.U,v,v,v),A6.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lK6.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lK7.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.aW(x.c.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,L.jh,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:355}
A.lK8.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=r.b,n=o.a
n=B.d(p?new D.e(n.c.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"):new D.e(n.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=p?Af.pk:AS.lI
w=r.c
x=B.b6(x,q,q,q,q,q,q,q,q,q,q,14*C.i.G(w,1,1.4),q,q)
if(p)v=o.a.c.gou()
else v=r.d.length===0?q:r.e
u=E.kE(n,x,!1,Ae.hI,v)
o=B.d(new D.e(o.a.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
t=E.kE(o,q,!1,Ae.i1,p&&r.d.length!==0?r.e:q)
p=y.p
s=e.b<242*w?B.h(B.a([u,t],p),C.k,q,C.b,C.j,6,C.c):F.D(B.a([F.R(u,1),F.R(t,1)],p),C.h,q,C.b,C.j,8,q,q)
o=e.d<1/0?C.a9:C.R
return B.h(B.a([new F.at(1,o,r.f,q),s],p),C.k,q,C.b,C.f,10,C.c)},
$S:16}
A.lFF.prototype={
$4(d,e,f,g){var x=null,w=e.toUpperCase()!==e.toLowerCase()?e.toUpperCase():e,v=this.a,u=this.b,t=this.c.a.c.b.b===H.ao?0:0.9
return E.Js(B.J(x,x,x,B.h(B.a([B.d(w,x,x,x,x,x,x,x,x,x,v.r.yt(u.ax,t),x,x,x,x,x),Ac.cK(C.F,B.d(f,x,x,x,x,x,x,x,x,x,v.w.u(u.at),x,x,x,x,x),A6.aB)],y.p),C.k,x,C.cU,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new G.ay("today-stat-"+d,y.O),Bb.q6,!1)},
$S:371}
A.lFE.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
x=(o==null?C.x:o).a_(1)
o=q.a
w=o.a.c
v=new D.e(w.b.b).dL(w.gj7().length)
u=new D.e(o.a.c.b.b).aY(q.b)
w=o.a.c.b.b
t=new A.epi(new D.e(w),q.c,e.b/x<230,p)
s=q.d
r=y.p
r=B.a([R.lT(p,B.a([new R.fu(p,p,B.a([s.$4("tasks",new D.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.an,s.$4("hours",new D.e(o.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],r))],y.S),AE.YV,P.dC,P.fE)],r)
if(e.d<1/0)r.push(F.R(t,1))
else r.push(new B.u(p,106*C.i.G(x,1,1.5),t,p))
return B.h(r,C.k,p,C.b,C.j,10,C.c)},
$S:16}
A.lFY.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.lFX.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=t.a,q=r.y,p=q||e.k(0,C.B),o=t.b,n=E.Cn(o),m=t.c,l=m.c
l.toString
l=E.bB(l)
if(l==null)l=$.bA()
x=p?1:0
w=E.a7M(n.cvK(l.as.a.c,x),o,q,!1)
v=e.k(0,C.t)
x=m.a.c
l=B.d(D.aW(r.b,x.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
n=t.d
u=r.d
m=B.d(n?x.c7(u)+A.nS3(m)+new D.e(m.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):x.c7(u),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
if(q)n=An.eq(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,Ao.aS,s,new B.aJ(B.dk(s,s,o.ax,s,C.kj,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.e))
else n=n?An.eq(s,s,s,s,s,s,s,s,new B.aJ(o.id,y.x),s,s,s,s,s,s,s,s,s,s,s,s,Ao.aS,s,A9.b4P):s
if(v){x=o.ok
x=w.cvh(x.C(0),x)}else x=w
return E.DK(!1,s,B.b8(E.o2(q?B.b6(At.cW,s,s,o.id,s,s,s,s,s,s,s,17,s,s):s,x,s,s,!1,C.n,s),24,new G.ay("today-plan-lead-"+r.a,y.O)),s,s,s,n,m,l,s)},
$S:z+30}
A.lVO.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.m0s.prototype={
$1(d){return new E.a7X(d,null)},
$S:z+32}
A.m_e.prototype={
$1(d){var x=null,w=B.a([this.a.$1(d)],y.p),v=this.b.$1(new A.m_d(d,this.c))
w.push(new A.c54(v,!0,x))
return F.a3(B.h(w,C.k,x,C.b,C.f,12,C.c),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+4}
A.m_d.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.m_f.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.b.$1(new A.m_b(d,q.e))
if(o==null)o=I.dWE
x=B.d(q.c,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=q.d.$1(d)
v=B.a([],y.p)
for(u=J.iI(o),t=u.gBV(o),t=B.fm(t,1,p,t.$ti.l("cs.E")),s=t.$ti,t=new B.dh(t,t.gag(0),s.l("dh<cs.E>")),s=s.l("cs.E");t.B();){r=t.d
if(r==null)r=s.a(r)
v.push(new E.B6(new B.N(r.b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r.a,p,!1,!1,K.Oc,p))}v.push(E.kE(B.d(new D.e(q.a.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.m_c(d)))
if(u.gf8(o))v.push(E.Ua(B.d(u.gb6(o).b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!1,p,p,u.gb6(o).a))
return F.a3(E.bfN(v,w,x),C.m,p,C.u,p,p,p,p,p,p,!1,C.y)},
$S:z+4}
A.m_b.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.m_c.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.m07.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bfN(B.a([E.bfH(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.m_g(d)),E.kE(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.m_h(d)),E.Ua(B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,x,new A.m_i(d))],y.p),u,v)},
$S:z+1}
A.m_g.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.m_h.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.m_i.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.m14.prototype={
$1(d){var x,w,v,u,t,s=null,r=this.a,q=r.a.c.b.b,p=B.d(new D.e(q).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),o=new D.e(q).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
q=new D.e(q).j("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.u)
for(w=0;w<4;++w){v=H.bJ[w]
u=new D.e(r.a.c.b.b)
t=v.a
x.push(new E.Hm([u.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.m0K(r,v),new B.c4(I.aaW[t],s,s,s,s,s,s,s,s,s,s,s,s,s),s))}x.push(new E.Hm(new D.e(r.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.nRy(r),A7.el,s))
x.push(new E.Hm(new D.e(r.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),r.gip(),Ak.C8,s))
u=r.a.c
if(u.as!=null)x.push(new E.Hm(new D.e(u.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),r.gic(),Y.pl,r.ON(C.cT)))
return E.bfN(C.aD,E.nJU(!0,x,q,o,new A.m0L(d),s),p)},
$S:z+1}
A.m0K.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.m0L.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$S:z+34}
A.lZJ.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Aufgaben",j="Zeiterfassung",i="Settings",h="\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a",g="Einstellungen",f=this.a,e=f.a.c
if(!e.f){e=e.b.b
x=B.d(new D.e(e).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.d2I(E.bT9(B.d(new D.e(e).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.lYz(f),x),l,!1,!0,l)}switch(e.r.a){case 0:e=A.oEU(f)
break
case 1:e=A.oza(f)
break
case 2:e=A.oCD(f)
break
case 3:e=A.oCC(f)
break
default:e=l}if(B.a2(d,C.aa,y.w).w.a.a<600){x=B.S(d,C.z)
x=x==null?l:x.gR()
w=(x==null?C.x:x).a_(1)>1.5}else w=!1
if(w){x=f.a.c
v=x.r
x=x.as
u=B.a([],y.T)
for(t=0;t<4;++t){s=H.bJ[t]
r=new D.e(f.a.c.b.b)
q=s.a
u.push(new M.dU([r.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),r.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),r.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),r.j(i,h,"\u8a2d\u5b9a",g)][q],new B.c4(I.aaW[q],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}p=B2.us(e,new A.lYA(f),u,!1,N.bl,l,l,new A.lYB(f),l,new A.lYM(f),v.a,x==null)}else{x=B.d("Stint",l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
v=B.a([],y.f)
for(u=y.E,t=0;t<4;++t){s=H.bJ[t]
r=s.a
q=I.aaW[r]
o=new D.e(f.a.c.b.b)
v.push(new E.a06(new G.ay(s,u),new B.c4(q,l,l,l,l,l,l,l,l,l,l,l,l,l),new B.N([o.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),o.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),o.j(i,h,"\u8a2d\u5b9a",g)][r],l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)))}u=f.a.c
p=new E.bSA(v,u.r.a,new A.lYX(f),e,l,x,u.as==null,l)}e=B.a([],y.cD)
for(x=G.a_(B.a([new B.v(f.w,N.aG),new B.v(f.x,N.bq),new B.v(f.y,N.bq),new B.v(f.z,N.aG)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new G.a0(v,x);u.B();){r=u.c
r=r>=0?new B.v(x+r,v.gF()):B.M(B.Y())
n=r.a
m=r.b
r=f.a.c.b.b
e.push(new E.a7Y(m.a,new D.e(r).gkh()[n].a,new B.N(new D.e(r).gkh()[n].b,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),m.b))}f=f.a.c
return E.nKn(p,f.gpH(),f.CW,e)},
$S:135}
A.lYz.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fc(H.bj)
return null},
$S:0}
A.lYM.prototype={
$1(d){return this.a.bw(H.bJ[d])},
$S:2}
A.lYA.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.c
o.toString
o=E.bB(o)
x=(o==null?$.bA():o).a
o=f.a
w=o.k(0,C.Y)
v=w?x.id:x.db
u=E.Cn(x)
t=w||o.k(0,C.B)?1:0
s=E.a7M(u.Ix(o.k(0,C.t)?x.ok:q,t),x,w,!1)
u=H.bJ[f.c]
t=y.p
r=F.D(B.a([B.mY(e.b,new B.bb(17,q,q,q,q,v,q,q,q),q),new E.u4(w,q,5,q)],t),C.h,q,C.b,C.f,3,q,q)
p=p.c
p.toString
p=E.bB(p)
return E.o2(new B.n(I.coW,B.h(B.a([r,B.d(e.a,q,q,q,q,q,q,q,q,q,(p==null?$.bA():p).c.x.u(v),C.a1,q,q,q,q)],t),C.h,q,C.b,C.f,0,C.c),q),s,new G.ay(u,y.E),q,!1,C.n,q)},
$S:z+35}
A.lYB.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=B.a([],y.p)
for(x=e.b,w=y.I,v=y.w,u=this.a,t=y.v,s=0;s<4;++s){r=H.bJ[s]
q=new D.e(u.a.c.b.b)
p=r.a
q=[q.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),q.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),q.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),q.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][p]
o=u.c.q(t)
o=o==null?l:o.w.c
if(o==null)o=$.bA()
n=d.q(w).w
m=B.a2(d,C.z,v)
m=m==null?l:m.w
m=m==null?l:m.gR()
if(m==null)m=C.x
k.push(new F.br(C.i.cd(W.ks(l,new B.bQ(q,l,l,C.a2,l,l,l,l,l,l,o.c.x),n,m)+12),C.a9,x[p],l))}return E.bfU(G.er(!0,F.D(k,C.h,l,C.b,C.j,2,l,l),!0,!1,C.H,!0,!1),A_.b1)},
$S:z+36}
A.lYX.prototype={
$1(d){return this.a.bw(H.bJ[d])},
$S:2}
A.iqa.prototype={
$2(d,e){var x,w,v,u,t=null,s=E.bB(d),r=(s==null?$.bA():s).c.r,q=this.a.c,p=q.toUpperCase()!==q.toLowerCase()
if(p)x=r
else{s=r.r
x=r.zy((s==null?12:s)+1,0)}w=p?q.toUpperCase():q
s=B.bf(t,t,t,t,t,t,t,t,t,x,w)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?t:u.gR()
if(W.ks(t,s,v,u==null?C.x:u)+12<=e.b)return E.ngP(B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))
return B.J(t,t,t,new B.n(AV.cm,B.h(B.a([B.d(w,t,t,t,t,t,t,q,t,t,x,t,t,t,t,t),K.Ay],y.p),C.k,t,C.b,C.j,4,C.c),t),!1,t,t,t,t,t,!1,t,!1,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)},
$S:10}
A.kQ1.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kQ2(w,v),t=new A.kQ3(w,v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.nJQ(q,new A.kPX(w,v),r,!1,x,new B.lN(v.b.b,x,x),I.dUR,x,new A.kPY(u),new A.kPZ(u),L.ia,s,"Stint")},
$S:z+37}
A.kQ2.prototype={
$1(d){var x=this.a
return new A.cmw(x.gfw(),new A.kQ0(x,this.b),x.f)},
$S:7}
A.kQ0.prototype={
$1(d){var x=this.b
new A.kQ_(this.a,d,x).$0()
x.W()},
$S:z+38}
A.kQ_.prototype={
$0(){var x=this.b
this.a.e=x.i(0,A0.o7)
this.c.c=x.i(0,X.i_)},
$S:0}
A.kQ3.prototype={
$1(d){var x=this.b,w=E.o5R(x.r,x.f,d)
if(x.c)return w.lD(X.i_)
if(this.a.e)return w.lD(A0.o7)
return w},
$S:z+39}
A.kPY.prototype={
$1(d){return B.a([A.nlg(this.a)],y.R)},
$S:153}
A.kPZ.prototype={
$1(d){return A.nlg(this.a)},
$S:103}
A.kPX.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.x}else q=new B.c0(q)
q=r.oJ(!0,q)
r=this.a
x=B.az(y.C,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kPV(r))}e.toString
return new O.hn(s,B.hx(Bc.Dq(new AP.hw(x,e,t),new A.kPW(r)),q),t)},
$S:z+40}
A.kPW.prototype={
$0(){var x=this.a.f.gbd()
return x==null?null:x.i8()},
$S:0}
A.kPV.prototype={
$0(){var x=this.a.f.gbd()
return x==null?null:x.hl()},
$S:0}
A.mde.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:131}
A.kSN.prototype={
$1(d){return d.gfs()===this.a.gfs()},
$S:496}
A.hwN.prototype={
$3(d,e,f){var x,w,v,u,t=null,s=e.k(0,C.G),r=e.k(0,C.B),q=this.b,p=E.Cn(q),o=this.a,n=o.x,m=r?1:0,l=s?B.z(q.cx,q.e,0.5):t,k=s?0.4:1
if(s)x=q.dx
else x=q.db
w=p.Se(l,E.q3(q,e),x,k,n/2,m)
m=this.c
v=new AJ.w(B.a([null,m.at.U],y.L),e)
k=E.K4(d,v.gdk())
x=E.xc(v,w)
q=w.d
l=m.a
u=q==null?l.db:q
u=m.z.OM(l,u)
m=u
m=B.a([B.bt(o.d,new B.bb(n*0.38,t,t,t,t,q,t,m,t))],y.p)
return new M.bj(k,N.a5,B.b8(E.o2(new B.ac(C.K,t,C.a0,C.m,m,t),x,t,t,!0,C.n,t),n,t),t)},
$S:z+27};(function installTearOffs(){var x=a._instance_0u
x(A.cjx.prototype,"giv","cf",3)
var w
x(w=A.brv.prototype,"gic","hl",31)
x(w,"gip","ed",3)
x(w,"gkT","i8",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.k,[A.cjs,A.aWR,A.bRN,A.cmw])
x(B.m,[A.cjx,A.cki,A.brv,A.eep])
x(B.dV,[A.l4o,A.l4p,A.l5e,A.l5b,A.l4D,A.ij8,A.l4c,A.l49,A.l3V,A.l3S,A.l2s,A.l39,A.jhI,A.m4t,A.lzv,A.lzs,A.lz6,A.lzm,A.lA4,A.iw3,A.iw2,A.lNx,A.lMk,A.lGB,A.lKc,A.lK6,A.lK8,A.lFE,A.lVO,A.lZJ,A.lYB,A.iqa,A.kQ1,A.kPX])
x(B.d8,[A.l4u,A.l4v,A.l4A,A.l4B,A.l4C,A.l4N,A.l4Y,A.l55,A.l56,A.l57,A.l58,A.l59,A.l5a,A.ij9,A.ij5,A.kgq,A.l4j,A.l4i,A.l4f,A.l42,A.l41,A.l3W,A.l3X,A.l3o,A.l3C,A.l3y,A.l3E,A.l2r,A.l2u,A.l2v,A.l3t,A.l3f,A.l2Z,A.l3_,A.l30,A.l31,A.l3e,A.l32,A.jhH,A.lzr,A.lz5,A.lz4,A.lza,A.lz9,A.lzq,A.lzh,A.lzi,A.lzj,A.lzl,A.lzk,A.lzU,A.lzV,A.lzW,A.iw4,A.iw_,A.iw0,A.iw1,A.lLX,A.lNY,A.lFG,A.lFH,A.lK5,A.lKg,A.lKf,A.lKb,A.lKd,A.lKe,A.lK4,A.lK7,A.lFF,A.lFX,A.m0s,A.m_e,A.m_d,A.m_f,A.m_b,A.m07,A.m14,A.m0L,A.lYM,A.lYA,A.lYX,A.kQ2,A.kQ0,A.kQ3,A.kPY,A.kPZ,A.mde,A.kSN,A.hwN])
x(B.i,[A.bYq,A.dSu,A.c54,A.dr4,A.epi,A.a0G,A.JI,A.d29,A.d3_])
x(B.dR,[A.ija,A.ij4,A.ij6,A.ij7,A.l3l,A.l3L,A.l3D,A.l3x,A.l2w,A.l2x,A.l2y,A.l3w,A.l3i,A.l2R,A.l2N,A.l2M,A.l2L,A.l3a,A.l3b,A.lzu,A.lzw,A.lzt,A.lzb,A.lz8,A.lzc,A.lzo,A.lzp,A.lzg,A.lzf,A.lze,A.lzd,A.lzN,A.lzM,A.lzL,A.lOk,A.lLY,A.lLZ,A.lM9,A.lK9,A.lKa,A.lFY,A.m_c,A.m_g,A.m_h,A.m_i,A.m0K,A.lYz,A.kQ_,A.kPW,A.kPV])
w(A.cjo,B.fv)
w(A.efh,B.eh)
w(A.eeq,E.b13)})()
B.cz(b.typeUniverse,JSON.parse('{"cjs":{"k":[],"b":[]},"aWR":{"k":[],"b":[]},"cki":{"m":["aWR"]},"brv":{"m":["cmw"]},"JI":{"i":[],"b":[]},"bRN":{"k":[],"b":[]},"cmw":{"k":[],"b":[]},"cjx":{"m":["cjs"]},"bYq":{"i":[],"b":[]},"dSu":{"i":[],"b":[]},"c54":{"i":[],"b":[]},"dr4":{"i":[],"b":[]},"epi":{"i":[],"b":[]},"a0G":{"i":[],"b":[]},"eep":{"m":["bRN"]},"efh":{"eh":["Fc"],"eh.T":"Fc"},"eeq":{"Fc":[]},"d29":{"i":[],"b":[]},"d3_":{"i":[],"b":[]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cA<r>"),h:x("eT"),k:x("aX"),I:x("e3"),c:x("o<bV>"),T:x("o<dU>"),U:x("o<+(dO<m<k>>,jv)>"),r:x("o<+act,label(~(),l)>"),R:x("o<d5<@>>"),s:x("o<l>"),j:x("o<B6>"),u:x("o<Hm>"),f:x("o<a06>"),A:x("o<Ju>"),_:x("o<Uh<en>>"),J:x("o<pT<eT>>"),Q:x("o<pT<rb>>"),V:x("o<pT<ef>>"),G:x("o<pT<l>>"),o:x("o<pT<ek>>"),P:x("o<pT<el>>"),Y:x("o<pT<r>>"),a:x("o<Ui<l>>"),d:x("o<a0b>"),cD:x("o<a7Y>"),S:x("o<fu>"),p:x("o<b>"),L:x("o<bg?>"),bs:x("al<fk>"),z:x("al<m<k>>"),cd:x("al<cki>"),t:x("al<brv>"),w:x("eU"),W:x("en"),by:x("rb"),b:x("+(dO<m<k>>,jv)"),F:x("+act,label(~(),l)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),C:x("h_"),X:x("ef"),N:x("l"),ch:x("Hm"),cr:x("Fc"),cy:x("Uh<en>"),D:x("pT<eT>"),Z:x("pT<rb>"),K:x("pT<ef>"),c9:x("pT<l>"),g:x("pT<ek>"),aj:x("pT<el>"),db:x("pT<r>"),a2:x("Ui<l>"),B:x("ek"),b3:x("el"),be:x("bl<r>"),E:x("ay<vL>"),O:x("ay<l>"),cb:x("ay<l?>"),l:x("b"),x:x("aJ<f?>"),e:x("aJ<aD?>"),v:x("bkb"),y:x("A"),i:x("r"),q:x("x"),d1:x("f?"),cM:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
I.cn1=new B.af(3,0,15,0)
I.coW=new B.K(1,7,1,7)
I.dk9=new B.j(58116,"Lucide","lucide_icons_flutter",!1)
I.dCP=new B.c4(Ag.lH,24,null,null,null,null,null,null,null,null,null,null,null,AU.oT)
I.dE4=new B.c4(Aj.kD,24,null,null,null,null,null,null,null,null,null,null,null,A9.b4x)
I.aaW=x([B3.aa2,Ag.lH,Aj.kD,AX.FV],B.L("o<j>"))
I.bjx=new A.efh()
I.dUR=x([I.bjx],B.L("o<eh<@>>"))
I.dWE=x([],y.r)
I.agF=new E.aMY(null,16,null)
I.e_O=x([I.agF,I.agF,I.agF],y.p)
I.cdm=new B.cx(C.y,C.b,C.j,C.k,null,C.c,null,12,I.e_O,null)
I.f0A=new E.bSI(I.cdm,null,!1,null)
I.fsU=new A.cjo(0,"done")
I.fsX=new A.cjo(1,"move")
I.ft_=new A.cjo(2,"delete")})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pgO","oc1",()=>{var w=E.o6z(),v=M.nbF("packages/lucide_icons_flutter/Lucide")
v.Rz($.a27().ir("packages/lucide_icons_flutter/assets/lucide.ttf"))
return B.zu(B.a([w,v.rG()],B.L("o<bX<~>>")),y.H)})
x($,"pfY","obe",()=>{var w,v,u,t,s=B.a([],B.L("o<oL>"))
for(w=$.nrc(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["Or6Pe/dShRdf4L4Fyk8kqLBBuOQ="]=a.current})($__dart_deferred_initializers__);