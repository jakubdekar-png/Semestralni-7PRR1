class RegistrationMailer < ApplicationMailer
  default from: "terminy@osu-portal.cz"

  def registered(term_registration)
    # potvrzeni ze se student zapsal na termin
    @term_registration = term_registration
    @exam_term = term_registration.exam_term
    @student = term_registration.student
    @subject = @exam_term.subject

    mail(
      to: @student.user.email,
      subject: I18n.t("mailers.registration.registered.subject", subject: @subject.code)
    )
  end

  def graded(term_registration)
    # upozorneni studentovi kdyz ucitel zapise nebo zmeni znamku
    @term_registration = term_registration
    @exam_term = term_registration.exam_term
    @student = term_registration.student
    @subject = @exam_term.subject
    @grade = term_registration.grade

    mail(
      to: @student.user.email,
      subject: I18n.t("mailers.registration.graded.subject", subject: @subject.code)
    )
  end

  def term_reminder(exam_term, student)
    # rucne poslana pripominka pred terminem
    @exam_term = exam_term
    @student = student
    @subject = exam_term.subject

    mail(
      to: @student.user.email,
      subject: I18n.t("mailers.registration.term_reminder.subject", subject: @subject.code)
    )
  end
end
