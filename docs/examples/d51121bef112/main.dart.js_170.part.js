((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
pIf(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.d1([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
qAC(d,e,f){var x
A:{if(D.cp===d||D.oy===d){x=e-f
break A}if(D.uc===d){x=e-0.5857864376269049*f
break A}if(D.a3j===d||D.a3k===d){x=e
break A}if(D.aju===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
oXd(d,e){var x,w=B.mU(d,e,0.3333333333333333)
w.toString
x=B.mU(d,e,0.6666666666666666)
x.toString
return new B.d1([d,w,x,e])},
pEk(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.d1([v,new B.q(s+t*m,u+w*m),new B.q(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
pFJ(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.pEk(new A.nDl(),new A.nDm(),2)
case 5:return A.pEk(new A.nDn(),new A.nDo(),2)
case 1:return D.eds
case 2:return B.a([A.oXd(C.k6,C.dm)],y.e)
case 3:return B.a([A.oXd(C.k6,G.zE),A.oXd(G.zE,C.dm)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.h.cD(x)))
v=new A.nDp()
u=B.a([C.k6],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.q(v.$2(1-(t-1)/x,e),r))
u.push(new B.q(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mU(s,p,0.3333333333333333)
o.toString
n=B.mU(s,p,0.6666666666666666)
n.toString
x.push(new B.d1([s,o,n,p]))}return x}},
qHu(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.q((i+t)/2,(h+s)/2)
C.d.kU(f,w)
C.d.a8p(f,w,B.a([new B.d1([p,new B.q(r,l),new B.q(i,h),g]),new B.d1([g,new B.q(t,s),new B.q(k,j),m])],x))}return f},
qF5(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ew(8,D.f76,!1,y.S)
for(x=y.e,w=J.cz(d),v=0;v<6;++v){u=D.Z7[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.qHu(A.pFJ(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.d1([new B.q(o.a+m.a*t,o.b+m.b*t),new B.q(l.a+k.a*t,l.b+k.b*t),new B.q(j.a+i.a*t,j.b+i.b*t),new B.q(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
nI6(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.Z7[x]===d?1:0)
return w},
oXc(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cz(d),w=J.cz(e),v=0;v<x.gaf(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
ahZ(d){var x,w,v
for(x=J.cz(d),w=0,v=1;v<x.gaf(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.Z7[w]},
eY7(d){var x,w,v,u=A.ahZ(d).a
for(x=J.cz(d),w=0;w<x.gaf(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
uo(d,e,f,g,h){var x=null
return new A.na(h,x,d,f,e?D.b8e:D.Gl,x,x,x,0,g)},
Z7(d){var x,w,v,u=null
A:{if(d instanceof A.na){x=d
break A}if(d instanceof B.ck){w=d.a
v=d.b
x=A.uo(v,!1,u,w,D.cp)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.uo(v,!1,u,w,D.oy)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.uo(v,!1,u,w,D.uc)
break A}if(d instanceof B.m_){w=d.a
x=A.uo(C.bv,!0,u,w,D.cp)
break A}x=u
break A}return x},
pnI(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.oXc(d.gal3(),e.gal3(),f)
if(d.gaCu()||e.gaCu()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.oXc(d.aJC(v),e.aJC(v),f))
u=C.d.cB(w,new A.hEe())
t=B.fR(d.a,e.a,f)
s=A.ahZ(x)
r=A.ahZ(w[0])
q=A.ahZ(w[1])
p=A.ahZ(w[2])
o=A.ahZ(w[3])
n=B.rC(d.d,e.d,f)
n.toString
m=A.pIf(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bt(l,e.e,f)
else l=f<0.5?l:e.e
k=A.eY7(x)
if(u)w=null
j=B.q9(d.x,e.x,f)
i=B.bt(d.y,e.y,f)
i.toString
return new A.na(s,new A.dgl(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fR(d.a,e.a,f)
t=A.ahZ(x)
s=B.rC(d.d,e.d,f)
s.toString
r=A.pIf(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bt(q,e.e,f)
else q=f<0.5?q:e.e
p=A.eY7(x)
o=B.q9(d.x,e.x,f)
n=B.bt(d.y,e.y,f)
n.toString
return new A.na(t,null,s,q,r,p,null,o,n,w)},
qef(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bu(d[x],e[x]))return!1
return!0},
Ps:function Ps(d,e){this.a=d
this.b=e},
nDl:function nDl(){},
nDm:function nDm(){},
nDn:function nDn(){},
nDo:function nDo(){},
nDp:function nDp(){},
dgl:function dgl(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hEn:function hEn(){},
na:function na(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
hEj:function hEj(){},
hEe:function hEe(){},
hEi:function hEi(){},
hEf:function hEf(d,e){this.a=d
this.b=e},
hEh:function hEh(d,e,f){this.a=d
this.b=e
this.c=f},
hEg:function hEg(d,e){this.a=d
this.b=e},
hEd:function hEd(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hEk:function hEk(){},
mv:function mv(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
hEl:function hEl(d){this.a=d},
hEm:function hEm(){},
egy:function egy(){},
egz:function egz(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[314],A)
D=c[869]
E=c[588]
G=c[816]
H=c[345]
F=c[410]
A.Ps.prototype={
a9(){return"RawCornerStyle."+this.b}}
A.dgl.prototype={
gaFo(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb2(d){return C.d.cB(this.gaFo(),new A.hEn())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.dgl&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga8(d){var x=this
return B.aM(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
mz(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.ao(s,", ")+")"},
N(d){return this.mz()}}
A.na.prototype={
gBl(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gal3(){var x=this.r
return x==null?A.nI6(this.b):x},
gaCu(){if(this.w==null){var x=this.c
x=x==null?null:x.gb2(0)
x=x===!1}else x=!0
return x},
aJC(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaFo()[d]
if(w!=null)return A.nI6(w)
return this.gal3()},
gaih(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cp){w=x.c
w=w==null?null:C.d.cB(w.gaFo(),new A.hEj())
w=w!==!1}return w},
aOG(d,e){var x=this,w=x.x
return new A.na(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.J:w).G(0,d),Math.max(x.y,e),x.a)},
rz(d){return this.aOG(d,0)},
gf6(){var x=this.a.ghX()
return new B.L(x,x,x,x)},
W(d){var x,w=this,v=w.a.W(d),u=w.d.bj(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bj(0,d)
return new A.na(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
amB(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.Gl
return new A.na(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bl(d){var x=null
return this.amB(x,x,x,d,x)},
jO(d){var x=null
return this.amB(d,x,x,x,x)},
aLE(d,e){return this.amB(d,e,null,null,null)},
kj(d,e){var x=A.Z7(d)
if(x!=null)return A.pnI(x,this,e)
return this.uU(d,e)},
kt(d,e){var x=A.Z7(d)
if(x!=null)return A.pnI(this,x,e)
return this.uV(d,e)},
bl8(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a5(a4),a1=d.x,a2=a1==null?null:a1.a5(a4)
if(a2==null)a2=C.J
x=a3.az(-a5)
w=new A.hEi()
v=new A.hEg(new A.hEf(d,w),new A.hEh(d,Math.max(x.gaF()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.C
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaCu()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aJC(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ew(4,d.gal3(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].ur(0,C.au)
o=g[1].ur(0,C.au)
f=g[2].ur(0,C.au)
e=B.qd(x,g[3].ur(0,C.au),f,a1,o).H0()
return new B.bC(x,B.a([new B.ao(e.e,e.f),new B.ao(e.r,e.w),new B.ao(e.x,e.y),new B.ao(e.z,e.Q)],y.K),m)},
a41(d,e,f){var x=this.bl8(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qd(x.a,w[3],t,v,u)},
cIm(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.q(a0,a1),new B.q(a2,a1),new B.q(a2,a3),new B.q(a0,a3)],y.g)
a3=$.B()
a0=B.a([],y.v)
x=new B.ac(a3.r,C.O,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.hEd(a4,u,s,r)
p=q.$1(C.k6)
a3=p.a
t=p.b
if(u===0){a3=new B.bn(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bO(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}else{a3=new B.as(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bO(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}o=a1?d:a7[u]
if(o==null)o=w
if(o==null)n=v
else n=a2&&A.eY7(o)==null?A.ahZ(o):d
if(n==null){o.toString
m=A.qF5(o,s,r)}else m=A.pFJ(n,s,r)
l=n===D.uc||n===D.a3j||n===D.a3k
for(a3=m.length,k=0;k<m.length;m.length===a3||(0,B.A)(m),++k){t=m[k].a
j=t[1]
i=t[2]
h=q.$1(t[3])
if(l){t=new B.as(h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bO(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null
continue}f=q.$1(j)
e=q.$1(i)
t=new B.oP(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bO(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.L(new B.df())
return x},
DE(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gaih()){x=new B.ac($.B().r,C.O,null,null,B.a([],y.v))
x.L(new B.fj(p.a41(d,e,f)))
return x}x=$.pW6()
B.lO(p)
w=x.a.get(p)
if(w==null){w=B.at(y.z,y.i)
x.a_(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bC(new B.D(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gaf(w)>=8)w.bM(0)
q=p.bl8(new B.w(0,0,0+v,0+t),e,f)
r=p.cIm(q.a,q.b,q.c)
w.a_(0,s,r)}return r.bN(new B.q(x,u))},
cQ(d,e){return this.DE(d,e,0)},
iC(d){return this.cQ(d,null)},
hy(d,e){return this.DE(d,e,this.a.ghX())},
mC(d){return this.hy(d,null)},
gqJ(){return!0},
mQ(d,e,f,g){if(this.gaih())d.bZ(this.a41(e,g,0),f)
else d.ab(this.DE(e,g,0),f)},
wQ(d,e,f){return this.mQ(d,e,f,null)},
fS(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b9)return
x=t.b
if(x===0){if(u.gaih())d.bZ(u.a41(e,f,0),t.lg())
else d.ab(u.DE(e,f,0),t.lg())
return}if(u.gaih()){x=u.a41(e,f,-t.gxa())
w=u.a41(e,f,t.ghX())
$.B()
v=B.G()
v.r=t.a.gt()
d.vb(x,w,v)
return}d.ab(u.DE(e,f,-(x*t.d)/2),t.lg())},
K(d,e){return this.fS(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.na&&e.a.j(0,x.a)&&e.b===x.b&&J.I(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bu(e.r,x.r)&&A.qef(e.w,x.w)&&J.I(e.x,x.x)&&e.y===x.y},
ga8(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.dc(v)
x=w.w
if(x==null)x=null
else x=B.dc(new B.rG(x,new A.hEk(),B.aP(x).m("rG<1,a8?>")))
return B.aM(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gBl())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.ao(t,", ")}t=u.c
v=t==null||t.gb2(0)?"":" "+t.mz()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.mv.prototype={
fT(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
buy(d,e){var x,w,v,u=this,t=null,s=d===E.bp
if(s||d===E.be)x=C.bv
else{x=u.fT(d)
x=B.fI(new B.ao(x,x))}w=s?D.b8e:D.Gl
v=s?u.r:t
return new A.na(u.a,t,x,v,w,u.w,t,t,0,e)},
FQ(d){return this.buy(d,C.q)},
aKx(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.be
x=d.b
if(x==null)x=E.be
w=d.c
if(w==null)w=E.be
v=d.d
if(v==null)v=E.be
if(i===x&&x===w&&w===v)return k.buy(i,e)
u=new A.hEl(k)
t=new A.hEm()
s=C.d.k(B.a([i,x,w,v],y.U),E.bp)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.na(k.a,j,new H.iU(r,q,p,u),l,new B.d1([o,n,m,t]),k.w,j,j,0,e)},
qv(d){return this.aKx(d,C.q)},
u8(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.mv(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
M7(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.mv(v,u,t,s,r,q,x.r,w)},
bvJ(d){var x=null
return this.M7(x,d,x,x,x,x)},
bvV(d){var x=null
return this.M7(x,x,x,x,d,x)},
bvQ(d){var x=null
return this.M7(x,x,x,d,x,x)},
bvN(d){var x=null
return this.M7(x,x,d,x,x,x)},
bvI(d){var x=null
return this.M7(d,x,x,x,x,x)},
bvX(d){var x=null
return this.M7(x,x,x,x,x,d)},
amC(d,e,f,g,h){return this.M7(d,e,f,g,h,null)},
a6U(d,e,f,g){return this.M7(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.mv&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bu(e.w,w.w)
else x=!0
return x},
ga8(d){var x=this,w=x.w
if(w==null)w=null
else w=B.dc(w)
return B.aM(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.egy.prototype={}
A.egz.prototype={}
var z=a.updateTypes(["y(Ps?)","ao(mV)","p(mV)"])
A.nDl.prototype={
$1(d){return new B.q(1-Math.sin(d),1-Math.cos(d))},
$S:233}
A.nDm.prototype={
$1(d){return new B.q(-Math.cos(d),Math.sin(d))},
$S:233}
A.nDn.prototype={
$1(d){return new B.q(Math.cos(d),Math.sin(d))},
$S:233}
A.nDo.prototype={
$1(d){return new B.q(-Math.sin(d),Math.cos(d))},
$S:233}
A.nDp.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.h.cA(e*d)/e},
$S:15}
A.hEn.prototype={
$1(d){return d==null},
$S:z+0}
A.hEj.prototype={
$1(d){return d==null||d===D.cp},
$S:z+0}
A.hEe.prototype={
$1(d){return A.eY7(d)==null},
$S:1864}
A.hEi.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cz(d),w=0,v=0;v<6;++v){u=D.Z7[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.qAC(u,e,f)}return w},
$S:815}
A.hEf.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:815}
A.hEh.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eR(this.c.$3(d,x,e)),0))},
$S:1866}
A.hEg.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ao(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.h.E(g,0,1)
if(g===0)return w
x=this.b
x=B.a5y(w,new B.ao(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1867}
A.hEd.prototype={
$1(d){var x=this,w=x.b
return x.a[w].ar(0,D.eml[w].bj(0,d.a*x.c)).ar(0,D.e6C[w].bj(0,d.b*x.d))},
$S:308}
A.hEk.prototype={
$1(d){return d},
$S:460}
A.hEl.prototype={
$1(d){var x
if(d===E.be||d===E.bp)x=C.au
else{x=this.a.fT(d)
x=new B.ao(x,x)}return x},
$S:z+1}
A.hEm.prototype={
$1(d){return d===E.bp?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Ps,B.fY)
v(B.d7,[A.nDl,A.nDm,A.nDn,A.nDo,A.hEn,A.hEj,A.hEe,A.hEi,A.hEf,A.hEg,A.hEd,A.hEk,A.hEl,A.hEm])
v(B.dU,[A.nDp,A.hEh])
v(B.a8,[A.egz,A.egy])
w(A.dgl,A.egz)
w(A.na,B.dh)
w(A.mv,A.egy)
x(A.egy,B.bD)
x(A.egz,B.bD)})()
B.cv(b.typeUniverse,JSON.parse('{"na":{"dh":[],"f4":[]}}'))
var y=(function rtii(){var x=B.M
return{_:x("r1"),b:x("o<V<p>>"),g:x("o<q>"),v:x("o<eM>"),K:x("o<ao>"),U:x("o<mV>"),e:x("o<+(q,q,q,q)>"),s:x("o<m>"),n:x("o<p>"),m:x("o<Ps?>"),H:x("V<p>"),i:x("iz"),z:x("+(D,nC?,p)"),S:x("+(q,q,q,q)"),Q:x("qV")}})();(function constants(){var x=a.makeConstList
D.uc=new A.Ps(2,"bevel")
D.cp=new A.Ps(0,"round")
D.Gl=new B.d1([0,0,0,0])
D.e6C=x([C.k6,C.dm,F.Kq,F.ou],y.g)
D.oy=new A.Ps(1,"continuous")
D.a3j=new A.Ps(3,"notch")
D.a3k=new A.Ps(4,"step")
D.aju=new A.Ps(5,"concave")
D.Z7=x([D.cp,D.oy,D.uc,D.a3j,D.a3k,D.aju],B.M("o<Ps>"))
D.eGF=new B.q(0.72,0)
D.eHe=new B.q(0.44,0)
D.b0E=new B.q(0.22,0.22)
D.f6U=new B.d1([C.k6,D.eGF,D.eHe,D.b0E])
D.eFw=new B.q(0,0.44)
D.eFY=new B.q(0,0.72)
D.f6V=new B.d1([D.b0E,D.eFw,D.eFY,C.dm])
D.eds=x([D.f6U,D.f6V],y.e)
D.eml=x([C.dm,F.Kq,F.ou,C.k6],y.g)
D.vR=new A.mv(D.cp,4,8,12,16,28,null,null)
D.b8e=new B.d1([1,1,1,1])
D.f76=new B.d1([C.E,C.E,C.E,C.E])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"r4O","pW6",()=>B.pP("RawCornerBorder paths"))})()};
(a=>{a["Lz8qnbnaZw1gT9XPYlAEhrRZf9U="]=a.current})($__dart_deferred_initializers__);