#include <R.h>
#include <Rmath.h>

void kernreg2 (double *x, double *y, int *n, double *b,
       double *g2, int *m, double *res2)
 {
 	int i,j;
 	double a1,a2,c;
 	for(i = 0; i < *m; i++){
 		a1 = 0.0;
 		a2 = 0.0;
 		for(j=0; j < *n; j++){
    			if(fabs((x[j] - g2[i])/ *b) <= 1.0){
 				c = 0.75 * (1.0-pow((x[j]-g2[i])/ *b,2.0))/ *b;
 				a1 += y[j] * c;
 				a2 += c;
    			}
 		}
		if(a2 > 0.0) res2[i] = a1/a2; 
		else res2[i] = 0.0;
 	}
 }