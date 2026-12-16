/**
 * math.inc
 *
 * General math functions
 */

#if defined __EKZ_API_MATH_INCLUDED__
  #endinput
#endif
#define __EKZ_API_MATH_INCLUDED__

/**
 * Checks whether a floating-point vec3 is zeroed.
 *
 * @param vec   The floating-point vector to check.
 *
 * @return      true if all three components are 0.0, false otherwise.
 */
stock bool:ekz_is_vector_zero_float(const Float:vec[3])
{
  return (vec[0] == 0.0 && vec[1] == 0.0 && vec[2] == 0.0);
}

/**
 * Checks whether an integer vec3 is zeroed.
 *
 * @param vec   The integer vector to check.
 *
 * @return      true if all three components are 0, false otherwise.
 */
stock bool:ekz_is_vector_zero_int(const vec[3])
{
  return (vec[0] == 0 && vec[1] == 0 && vec[2] == 0);
}
