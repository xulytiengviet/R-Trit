#include <R.h>
#include <Rinternals.h>
#include <R_ext/Rdynload.h>
#include <limits.h>
#include <stdint.h>
_Static_assert(sizeof(int)==sizeof(int32_t), "R integers must be 32 bit");
static SEXP abi(void){return Rf_ScalarInteger(1);}

extern int rv_digits(const int*,double*,int);
extern int rv_counts(const int*,int*,int,int);
extern int rv_rms(const double*,double*,int,int);
extern void rv_edit(const int*,const int*,int*,double*,int,int,int);

static void check_input(SEXP x, int type, int mat){
    if(TYPEOF(x)!=type || XLENGTH(x)>INT_MAX/3 ||
       (mat && (!Rf_isMatrix(x) || Rf_nrows(x)<1 || Rf_ncols(x)<1)))
        Rf_error("Invalid type, shape or size");
}
static SEXP digits(SEXP x){
    check_input(x,INTSXP,0);
    int n=LENGTH(x);
    SEXP dst=PROTECT(Rf_allocMatrix(REALSXP,n,3));
    if(rv_digits(INTEGER(x),REAL(dst),n)) Rf_error("Invalid integer or out of range");
    UNPROTECT(1);
    return dst;
}
static SEXP counts(SEXP x, SEXP bins){
    check_input(x,INTSXP,0);
    if(TYPEOF(bins)!=INTSXP || XLENGTH(bins)!=1) Rf_error("Expected a single integer");
    int k=INTEGER(bins)[0];
    if(k<1 || k>10000000) Rf_error("Invalid number of bins");
    SEXP dst=PROTECT(Rf_allocVector(INTSXP,k));
    if(rv_counts(INTEGER(x),INTEGER(dst),LENGTH(x),k)) Rf_error("Invalid integer or out of range");
    UNPROTECT(1);
    return dst;
}
static SEXP rms(SEXP x){
    check_input(x,REALSXP,1);
    SEXP dst=PROTECT(Rf_allocVector(REALSXP,Rf_ncols(x)));
    if(rv_rms(REAL(x),REAL(dst),Rf_ncols(x),Rf_nrows(x))) Rf_error("Expected finite samples");
    UNPROTECT(1);
    return dst;
}
static SEXP edit(SEXP a, SEXP b){
    check_input(a,INTSXP,1);
    check_input(b,INTSXP,1);
    if(Rf_ncols(a)!=Rf_ncols(b)) Rf_error("One column per pair");
    int n=Rf_nrows(a), m=Rf_nrows(b), k=Rf_ncols(a);
    if((double)n*m*k>5e7) Rf_error("Edit batch too large");
    SEXP dst=PROTECT(Rf_allocVector(REALSXP,k));
    int *tmp=(int *)R_alloc((size_t)m+1,sizeof(int));
    rv_edit(INTEGER(a),INTEGER(b),tmp,REAL(dst),n,m,k);
    UNPROTECT(1);
    return dst;
}
static const R_CallMethodDef methods[]={
    {"abi",(DL_FUNC)&abi,0},{"trits",(DL_FUNC)&digits,1},{"counts",(DL_FUNC)&counts,2},
    {"rms",(DL_FUNC)&rms,1},{"edit",(DL_FUNC)&edit,2},
    {NULL,NULL,0}
};
void R_init_rtrit(DllInfo *dll){
    R_registerRoutines(dll,NULL,methods,NULL,NULL);
    R_useDynamicSymbols(dll,FALSE);
    R_forceSymbols(dll,TRUE);
}
